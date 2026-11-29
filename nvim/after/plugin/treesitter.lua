-- VS Code handles syntax highlighting; treesitter highlighting/folding clashes.
if vim.g.vscode then
  return
end

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local ft = vim.bo[args.buf].filetype
    if ft == "" then return end
    local lang = vim.treesitter.language.get_lang(ft)
    if lang and pcall(vim.treesitter.language.inspect, lang) then
      vim.treesitter.start(args.buf, lang)
      vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      -- Only languages with an indents query (not e.g. commonlisp) can use
      -- treesitter indentation; the rest keep their ftplugin's indentexpr.
      if vim.treesitter.query.get(lang, "indents") then
        vim.bo.indentexpr = "v:lua.require('nvim-treesitter.indent').get_indent(v:lnum)"
      end
    end
  end,
})
