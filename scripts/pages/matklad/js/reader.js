// 代码高亮：与原站使用同一版本的 highlight.js 和同样的规则，只是原站在构建时运行，这里在浏览器中运行。
// 没有 JavaScript 时，代码仍带行号，只是没有颜色。
import hljs from "./highlight.min.js";
import latex from "./latex.min.js";
import nix from "./nix.min.js";
import x86asm from "./x86asm.min.js";
import zig from "./zig.js";

hljs.configure({ classPrefix: "hl-" });
hljs.registerLanguage("latex", latex);
hljs.registerLanguage("nix", nix);
hljs.registerLanguage("x86asm", x86asm);
hljs.registerLanguage("Zig", zig);
hljs.registerLanguage("ungrammar", () => ({
  name: "ungrammar",
  contains: [
    { className: "string", begin: "\\'", end: "\\'" },
    { scope: "literal", match: "[A-Z][_a-zA-Z0-9]*(?= =)" },
  ],
}));

const escape = (s) => s.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");

function console_spans(source) {
  let continued = false;
  return source.split("\n").map((line) => {
    if (continued || line.startsWith("$ ")) {
      const first = !continued;
      continued = line.endsWith("\\");
      return first ? `<span class="hl-title function_">$</span> ${escape(line.slice(2))}` : escape(line);
    }
    return `<span class="${line.startsWith("#") ? "hl-comment" : "hl-output"}">${escape(line)}</span>`;
  }).join("\n");
}

for (const code of document.querySelectorAll("figure.code-block code[data-lang]")) {
  const lines = [...code.querySelectorAll(":scope > .line")];
  const language = code.dataset.lang;
  const known = language === "console" || hljs.getLanguage(language);
  if (!known || language === "adoc") continue;
  const source = lines.map((line) => line.textContent).join("\n");
  const markup = language === "console"
    ? console_spans(source)
    : hljs.highlight(source, { language, ignoreIllegals: true }).value;
  // 跨行的 span 在每行末尾关闭，在下一行开头重新打开。
  const open = [];
  const split = markup.replace(/(<span [^>]+>)|(<\/span>)|(\n)/g, (match) => {
    if (match === "\n") return "</span>".repeat(open.length) + "\n" + open.join("");
    if (match === "</span>") open.pop();
    else open.push(match);
    return match;
  }).split("\n");
  lines.forEach((line, i) => {
    const marks = [...line.querySelectorAll(".callout")];
    line.innerHTML = split[i] ?? "";
    line.append(...marks);
  });
}
// 注释排成斜体，其中的汉字保持直立。
for (const comment of document.querySelectorAll(".hl-comment")) {
  comment.innerHTML = comment.innerHTML.replace(/[\p{Script=Han}，。；：？！、“”‘’（）《》]+/gu, '<span class="han">$&</span>');
}
