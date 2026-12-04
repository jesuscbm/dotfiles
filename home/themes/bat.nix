# bat syntax theme from dms/theme.json (TextMate .tmTheme). Monocolor: structure in purples,
# strings lighter, comments dim; pink only for errors and deletions.
palette:
let
  p = palette;
  rule = name: scope: fg: extra: ''
    <dict>
      <key>name</key><string>${name}</string>
      <key>scope</key><string>${scope}</string>
      <key>settings</key><dict><key>foreground</key><string>${fg}</string>${extra}</dict>
    </dict>'';
  italic = "<key>fontStyle</key><string>italic</string>";
  bold = "<key>fontStyle</key><string>bold</string>";
in ''
  <?xml version="1.0" encoding="UTF-8"?>
  <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
  <plist version="1.0"><dict>
  <key>name</key><string>purple</string>
  <key>settings</key><array>
    <dict><key>settings</key><dict>
      <key>background</key><string>${p.background}</string>
      <key>foreground</key><string>${p.surfaceText}</string>
      <key>caret</key><string>${p.primary}</string>
      <key>selection</key><string>${p.primaryContainer}</string>
      <key>lineHighlight</key><string>${p.surfaceContainer}</string>
      <key>gutterForeground</key><string>${p.outline}</string>
    </dict></dict>
    ${rule "Comment" "comment, punctuation.definition.comment" p.outline italic}
    ${rule "Keyword" "keyword, storage, keyword.operator.word" p.primary ""}
    ${rule "Operator" "keyword.operator, punctuation.separator, punctuation.terminator" p.surfaceVariantText ""}
    ${rule "String" "string, punctuation.definition.string" p.tertiary ""}
    ${rule "Escape" "constant.character.escape, string.regexp" p.warning ""}
    ${rule "Number/constant" "constant.numeric, constant.language, constant.other, support.constant" p.secondary ""}
    ${rule "Function" "entity.name.function, support.function, meta.function-call" p.onPrimaryContainer ""}
    ${rule "Type" "entity.name.type, entity.name.class, support.type, support.class, storage.type" p.secondary bold}
    ${rule "Variable" "variable, variable.parameter" p.surfaceText ""}
    ${rule "Tag" "entity.name.tag, meta.tag" p.primary ""}
    ${rule "Attribute" "entity.other.attribute-name" p.secondary italic}
    ${rule "Heading" "markup.heading, entity.name.section" p.primary bold}
    ${rule "Emphasis" "markup.italic" p.surfaceText italic}
    ${rule "Strong" "markup.bold" p.onPrimaryContainer bold}
    ${rule "Link" "markup.underline.link, string.other.link" p.tertiary ""}
    ${rule "Code" "markup.raw, markup.inline.raw" p.tertiary ""}
    ${rule "Inserted" "markup.inserted" p.secondary ""}
    ${rule "Deleted" "markup.deleted" p.error ""}
    ${rule "Changed" "markup.changed" p.warning ""}
    ${rule "Diff header" "meta.diff.header, meta.diff.range" p.primary bold}
    ${rule "Invalid" "invalid" p.error bold}
  </array>
  </dict></plist>
''
