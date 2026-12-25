export const grammar = {
  defaultToken: "identifier",
  keywords: [
    "module", "where", "import", "data", "type", "newtype", "class", "instance", "derive", "let", "in",
    "case", "of", "if", "then", "else", "do", "ado", "forall", "foreign", "as", "hiding", "infixl",
    "infixr", "infix",
  ],
  operators: /[:!#$%&*+./<=>?@\\^|~-]+/,
  tokenizer: {
    root: [
      [/\{-/, "comment", "@comment"],
      [/--(?![:!#$%&*+./<=>?@\\^|~]).*$/, "comment"],
      [/"""/, "string", "@rawString"],
      [/"/, "string", "@string"],
      [/'(?:[^'\\]|\\.)'/, "string"],
      [/\b\d+(\.\d+)?([eE][+-]?\d+)?\b|\b0x[0-9a-fA-F]+\b/, "number"],
      [/[A-Z][\w']*(\.[A-Z][\w']*)*/, "type"],
      [/[a-z_][\w']*/, { cases: { "@keywords": "keyword", "@default": "identifier" } }],
      [/[(){}[\],;`]/, "delimiter"],
      [/@operators/, "operator"],
      [/\s+/, "white"],
    ],
    comment: [
      [/[^{-]+/, "comment"],
      [/\{-/, "comment", "@push"],
      [/-\}/, "comment", "@pop"],
      [/[{-]/, "comment"],
    ],
    string: [
      [/[^"\\]+/, "string"],
      [/\\./, "string"],
      [/"/, "string", "@pop"],
    ],
    rawString: [
      [/"""/, "string", "@pop"],
      [/[^"]+|"/, "string"],
    ],
  },
};

export function highlight(text) {
  const states = ["root"];
  return text.split(/\r\n|\r|\n/).map((line) => {
    const tokens = [];
    for (let at = 0; at < line.length; ) {
      let kind = grammar.defaultToken;
      let end = at + 1;
      for (const [pattern, action, next] of grammar.tokenizer[states.at(-1)]) {
        const rule = new RegExp(pattern.source.replaceAll("@operators", `(?:${grammar.operators.source})`), "y");
        rule.lastIndex = at;
        const match = rule.exec(line);
        if (!match) continue;
        kind = action.cases ? action.cases[grammar.keywords.includes(match[0]) ? "@keywords" : "@default"] : action;
        end = rule.lastIndex;
        if (next === "@pop") states.pop();
        else if (next) states.push(next === "@push" ? states.at(-1) : next.slice(1));
        break;
      }
      tokens.push({ kind, text: line.slice(at, end) });
      at = end;
    }
    return tokens;
  });
}
