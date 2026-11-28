import { readFileSync, readdirSync } from 'node:fs'
import { join, relative } from 'node:path'
import { fileURLToPath } from 'node:url'
import postcss from 'postcss'
import ts from 'typescript'
import { parse } from 'vue/compiler-sfc'

const frontend = fileURLToPath(new URL('../', import.meta.url))
const src = join(frontend, 'src')
const typography = join(src, 'styles/typography.css')
const properties = new Set(['font', 'font-family', 'font-size', 'font-weight', 'line-height'])
const tokenPattern = /^--(?:el-)?(?:font(?:-size|-family|-weight)|line-height)-/
const tokens = new Set()
const errors = []

postcss.parse(readFileSync(typography, 'utf8'), { from: typography }).walkDecls(declaration => {
  if (tokenPattern.test(declaration.prop)) tokens.add(declaration.prop)
})

function report(file, line, message) {
  errors.push(`${relative(frontend, file)}:${line} ${message}`)
}

function checkCss(css, file, startLine = 1) {
  postcss.parse(css, { from: file }).walkDecls(({ prop, value, source }) => {
    const line = startLine + source.start.line - 1
    if (tokenPattern.test(prop)) {
      report(file, line, `请在 styles/typography.css 中定义排版变量 ${prop}`)
    } else if (properties.has(prop.toLowerCase()) && value !== 'inherit') {
      const token = /^var\(\s*(--[\w-]+)\s*\)$/.exec(value)?.[1]
      if (!token || !token.startsWith(`--${prop.toLowerCase()}-`) || !tokens.has(token)) {
        report(file, line, `请为 ${prop} 使用已定义的排版变量，当前值为 ${value}`)
      }
    }
  })
}

function checkStyleBinding(binding, file, line) {
  const source = ts.createSourceFile('style.ts', `(${binding})`, ts.ScriptTarget.Latest, true)
  const statement = source.statements[0]
  const expression = statement && ts.isExpressionStatement(statement) && statement.expression
  const object = expression && ts.isParenthesizedExpression(expression) && expression.expression

  if (!object || !ts.isObjectLiteralExpression(object)) {
    report(file, line, '动态 style 请使用键名固定的对象字面量，排版由样式表控制')
    return
  }

  for (const property of object.properties) {
    const key = property.name
    if (!key || !(ts.isIdentifier(key) || ts.isStringLiteral(key))) {
      report(file, line, '动态 style 请使用明确的属性名，排版由样式表控制')
      continue
    }
    const name = key.text.replace(/[A-Z]/g, letter => '-' + letter.toLowerCase())
    if (properties.has(name) || tokenPattern.test(name)) {
      report(file, line, `请在样式表中设置 ${name}，并引用共享排版变量`)
    }
  }
}

function checkTemplate(node, file) {
  for (const prop of node.props ?? []) {
    if (prop.name === 'style' && prop.value) {
      checkCss(`x {${prop.value.content}}`, file, prop.value.loc.start.line)
    } else if (prop.name === 'bind' && prop.arg?.isStatic && prop.arg.content === 'style') {
      checkStyleBinding(prop.exp?.content ?? '', file, prop.loc.start.line)
    }
  }
  if (Array.isArray(node.children)) {
    for (const child of node.children) checkTemplate(child, file)
  }
}

for (const entry of readdirSync(src, { recursive: true, withFileTypes: true })) {
  if (!entry.isFile()) continue
  const file = join(entry.parentPath, entry.name)
  if (file.endsWith('.css') && file !== typography) {
    checkCss(readFileSync(file, 'utf8'), file)
  } else if (file.endsWith('.vue')) {
    const { descriptor } = parse(readFileSync(file, 'utf8'), { filename: file })
    for (const style of descriptor.styles) checkCss(style.content, file, style.loc.start.line)
    if (descriptor.template?.ast) checkTemplate(descriptor.template.ast, file)
  }
}

if (errors.length) {
  console.error(errors.join('\n'))
  process.exitCode = 1
} else {
  console.log('前端排版契约检查通过')
}
