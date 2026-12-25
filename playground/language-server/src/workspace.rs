use std::collections::HashSet;
use std::sync::Arc;

use building::QueryEngine;
use building::lifecycle::{
    AnalysisInvalidation, DiskObservation, DocumentKind, FileLifecycle, ForeignEvent,
    LifecycleChange, LifecycleEvent, SourceEvent, SourceUnitKey,
};
use files::{FileId, ForeignSourceKind};
use iris_analysis::completion::SuggestionsCache;
use iris_analysis::position::PositionEncoding;
use iris_analysis::symbols::WorkspaceSymbolsCache;
use iris_analysis::{AnalyzerCapabilities, AnalyzerContext, AnalyzerError, AnalyzerHost};
use lsp_types::Uri;
use prim_constants::MODULE_MAP;
use serde::Deserialize;

pub const PROJECT_ROOT: &str = "file:///project/";
pub const PACKAGES_ROOT: &str = "file:///packages/";
pub const PRIM_ROOT: &str = "file:///prim/";

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum SourceMetadata {
    Prim,
    Package,
    Project,
}

#[derive(Deserialize)]
pub struct PackageFile {
    pub path: String,
    pub text: String,
}

#[derive(Deserialize)]
pub struct Package {
    pub name: String,
    pub files: Vec<PackageFile>,
}

pub struct Workspace {
    pub engine: QueryEngine,
    pub files: FileLifecycle<i32, SourceMetadata>,
    pub suggestions: SuggestionsCache,
    pub workspace_symbols: WorkspaceSymbolsCache,
    pub position_encoding: PositionEncoding,
    pub capabilities: AnalyzerCapabilities,
}

impl Default for Workspace {
    fn default() -> Workspace {
        let engine = QueryEngine::default();
        let mut files = FileLifecycle::default();
        for (name, content) in MODULE_MAP {
            let unit = source_unit(&format!("{PRIM_ROOT}{name}.purs"));
            let event = LifecycleEvent::Source {
                unit,
                event: SourceEvent::DiskObserved {
                    disk: DiskObservation::Found(Arc::from(*content)),
                    metadata: SourceMetadata::Prim,
                },
            };
            let change = files.apply(&engine, event);
            let id = change
                .changed_sources()
                .next()
                .expect("invariant violated: Prim source lifecycle did not insert a source");
            engine.insert_module_file(name, id);
        }
        Workspace {
            engine,
            files,
            suggestions: SuggestionsCache::default(),
            workspace_symbols: WorkspaceSymbolsCache::default(),
            position_encoding: PositionEncoding::Utf16,
            capabilities: AnalyzerCapabilities::default(),
        }
    }
}

impl Workspace {
    pub fn analyzer(&self) -> Analyzer<'_> {
        Analyzer {
            engine: &self.engine,
            files: &self.files,
            position_encoding: self.position_encoding,
            capabilities: self.capabilities,
        }
    }

    pub fn analyzer_with_caches(
        &mut self,
    ) -> (Analyzer<'_>, &mut SuggestionsCache, &mut WorkspaceSymbolsCache) {
        let analyzer = Analyzer {
            engine: &self.engine,
            files: &self.files,
            position_encoding: self.position_encoding,
            capabilities: self.capabilities,
        };
        (analyzer, &mut self.suggestions, &mut self.workspace_symbols)
    }

    pub fn apply(
        &mut self,
        events: impl IntoIterator<Item = LifecycleEvent<i32, SourceMetadata>>,
    ) -> LifecycleChange {
        let change = self.files.apply_all(&self.engine, events);
        if !matches!(change.analysis(), AnalysisInvalidation::None) {
            self.suggestions = SuggestionsCache::default();
            self.workspace_symbols = WorkspaceSymbolsCache::default();
        }
        change
    }

    pub fn set_packages(&mut self, packages: Vec<Package>) -> LifecycleChange {
        let mut events = Vec::new();
        for package in packages {
            for file in package.files {
                let locator = format!("{PACKAGES_ROOT}{}/{}", package.name, file.path);
                let Some((kind, unit)) = document_unit(&locator) else {
                    continue;
                };
                let disk = DiskObservation::Found(Arc::from(file.text));
                events.push(match kind {
                    DocumentKind::Source => LifecycleEvent::Source {
                        unit,
                        event: SourceEvent::DiskObserved {
                            disk,
                            metadata: SourceMetadata::Package,
                        },
                    },
                    DocumentKind::Foreign(kind) => LifecycleEvent::Foreign {
                        unit,
                        kind,
                        event: ForeignEvent::DiskObserved { disk },
                    },
                });
            }
        }
        self.apply(events)
    }

    pub fn change_packages(&mut self, added: Vec<Package>, removed: &[String]) -> LifecycleChange {
        let roots = removed.iter().map(|name| format!("{PACKAGES_ROOT}{name}/")).collect::<Vec<_>>();
        let mut events = Vec::new();
        for id in self.files.source_ids() {
            let Some(path) = self.files.source_path(id) else {
                continue;
            };
            if !roots.iter().any(|root| path.starts_with(root)) {
                continue;
            }
            let unit = source_unit(&path);
            for kind in ForeignSourceKind::ALL {
                events.push(LifecycleEvent::Foreign {
                    unit: SourceUnitKey::clone(&unit),
                    kind,
                    event: ForeignEvent::DiskObserved { disk: DiskObservation::NotFound },
                });
            }
            events.push(LifecycleEvent::Source {
                unit,
                event: SourceEvent::DiskObserved {
                    disk: DiskObservation::NotFound,
                    metadata: SourceMetadata::Package,
                },
            });
        }
        let mut change = self.apply(events);
        if !added.is_empty() {
            change.combine(self.set_packages(added));
            self.reopen_project_sources();
        }
        change
    }

    fn reopen_project_sources(&mut self) {
        let mut events = Vec::new();
        for id in self.project_sources() {
            let (Some(path), Some(version), Ok(text)) =
                (self.files.source_path(id), self.files.source_version(id), self.engine.content(id))
            else {
                continue;
            };
            let unit = source_unit(&path);
            events.push(LifecycleEvent::Source {
                unit: SourceUnitKey::clone(&unit),
                event: SourceEvent::Closed { disk: DiskObservation::NotFound },
            });
            events.push(LifecycleEvent::Source {
                unit,
                event: SourceEvent::Opened { text, version, metadata: SourceMetadata::Project },
            });
        }
        self.apply(events);
    }

    pub fn project_sources(&self) -> impl Iterator<Item = FileId> + '_ {
        self.files.source_ids().filter(|file_id| {
            self.files.source_metadata(*file_id) == Some(&SourceMetadata::Project)
        })
    }
}

pub struct Analyzer<'a> {
    pub engine: &'a QueryEngine,
    files: &'a FileLifecycle<i32, SourceMetadata>,
    position_encoding: PositionEncoding,
    capabilities: AnalyzerCapabilities,
}

impl Analyzer<'_> {
    pub fn with_context<T>(
        &self,
        action: impl FnOnce(&AnalyzerContext<PlaygroundHost<'_>>) -> T,
    ) -> T {
        let host = PlaygroundHost { engine: self.engine, files: self.files, scope: None };
        let context = AnalyzerContext::new(&host, self.position_encoding, self.capabilities);
        action(&context)
    }

    pub fn with_type_search_context<T>(
        &self,
        action: impl FnOnce(&AnalyzerContext<PlaygroundHost<'_>>) -> Result<T, AnalyzerError>,
    ) -> Result<T, AnalyzerError> {
        let mut pending = self
            .files
            .source_ids()
            .filter(|id| self.files.source_metadata(*id) == Some(&SourceMetadata::Project))
            .collect::<Vec<_>>();
        let mut scope = HashSet::new();
        while let Some(id) = pending.pop() {
            if !scope.insert(id) {
                continue;
            }
            let module = self.engine.indexed(id)?;
            pending.extend(
                module
                    .imports
                    .values()
                    .filter_map(|import| self.engine.module_file(import.name.as_deref()?)),
            );
        }
        let host = PlaygroundHost { engine: self.engine, files: self.files, scope: Some(scope) };
        action(&AnalyzerContext::new(&host, self.position_encoding, self.capabilities))
    }
}

pub struct PlaygroundHost<'a> {
    engine: &'a QueryEngine,
    files: &'a FileLifecycle<i32, SourceMetadata>,
    scope: Option<HashSet<FileId>>,
}

impl AnalyzerHost for PlaygroundHost<'_> {
    type Queries = QueryEngine;

    fn queries(&self) -> &QueryEngine {
        self.engine
    }

    fn file_id(&self, uri: &str) -> Option<FileId> {
        self.files.source_id(uri)
    }

    fn file_uri(&self, file_id: FileId) -> Result<Option<Uri>, url::ParseError> {
        let Some(uri) = self.files.source_path(file_id) else {
            return Ok(None);
        };
        Uri::parse(&uri).map(Some)
    }

    fn source_files(&self) -> impl Iterator<Item = FileId> {
        self.files.source_ids().filter(|id| self.scope.as_ref().is_none_or(|ids| ids.contains(id)))
    }

    fn is_editable(&self, file_id: FileId) -> bool {
        self.files.source_metadata(file_id) == Some(&SourceMetadata::Project)
    }
}

pub fn document_kind(locator: &str) -> Option<DocumentKind> {
    if locator.ends_with(".purs") {
        Some(DocumentKind::Source)
    } else if locator.ends_with(".js") {
        Some(DocumentKind::Foreign(ForeignSourceKind::JavaScript))
    } else if locator.ends_with(".jsx") {
        Some(DocumentKind::Foreign(ForeignSourceKind::Jsx))
    } else {
        None
    }
}

pub fn source_unit(source: &str) -> SourceUnitKey {
    SourceUnitKey::with_foreign_sources(source, sibling(source, "js"), sibling(source, "jsx"))
}

pub fn document_unit(locator: &str) -> Option<(DocumentKind, SourceUnitKey)> {
    let kind = document_kind(locator)?;
    let unit = match kind {
        DocumentKind::Source => source_unit(locator),
        DocumentKind::Foreign(_) => source_unit(&sibling(locator, "purs")),
    };
    Some((kind, unit))
}

fn sibling(locator: &str, extension: &str) -> String {
    let name_start = locator.rfind('/').map_or(0, |index| index + 1);
    let stem_end = locator[name_start..]
        .rfind('.')
        .filter(|index| *index > 0)
        .map_or(locator.len(), |index| name_start + index);
    format!("{}.{extension}", &locator[..stem_end])
}
