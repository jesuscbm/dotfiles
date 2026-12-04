# Telegram Desktop theme from dms/theme.json. Telegram ignores Qt/GTK theming and only reads
# .tdesktop-theme files, which it copies in when you load one, so this builds the file and you
# apply it once: Settings > Chat Settings > ⋮ > Load from file >
# ~/.local/share/telegram-themes/purple.tdesktop-theme  (again after changing the palette).
# Keys not set here fall back to related keys (e.g. dialogsBg follows windowBg).
{ runCommand, zip, imagemagick }:
palette:
let
  p = palette;
  colors = with p; {
    windowBg = background; windowFg = surfaceText;
    windowBgOver = surfaceContainer; windowBgRipple = surfaceContainerHigh; windowFgOver = surfaceText;
    windowSubTextFg = surfaceVariantText; windowSubTextFgOver = surfaceVariantText;
    windowBoldFg = surfaceText; windowBoldFgOver = surfaceText;
    windowBgActive = primary; windowFgActive = primaryText; windowActiveTextFg = primary;
    windowShadowFg = "#00000066"; windowShadowFgFallback = surfaceContainerLowest; shadowFg = "#00000033";
    activeButtonBg = primary; activeButtonBgOver = tertiary; activeButtonBgRipple = secondary;
    activeButtonFg = primaryText; activeButtonFgOver = primaryText; activeButtonSecondaryFg = primaryContainer;
    lightButtonBg = background; lightButtonBgOver = surfaceContainer; lightButtonBgRipple = surfaceContainerHigh;
    lightButtonFg = primary; lightButtonFgOver = primary;
    attentionButtonFg = error; attentionButtonFgOver = error;
    activeLineFg = primary; activeLineFgError = error; inputBorderFg = outlineVariant;
    placeholderFg = outline; placeholderFgActive = outlineVariant;
    menuBg = surfaceContainer; menuBgOver = surfaceContainerHigh; menuBgRipple = surfaceContainerHighest;
    menuIconFg = surfaceVariantText; menuIconFgOver = surfaceText; menuFgDisabled = outline;
    menuSeparatorFg = outlineVariant; menuSubmenuArrowFg = outline;
    scrollBarBg = "${outline}80"; scrollBarBgOver = outline; scrollBg = "${outlineVariant}40"; scrollBgOver = "${outlineVariant}80";
    titleBg = surfaceContainerLowest; titleBgActive = surfaceContainerLowest;
    titleFg = surfaceVariantText; titleFgActive = surfaceText;
    titleButtonBg = surfaceContainerLowest; titleButtonFg = surfaceVariantText;
    titleButtonBgOver = surfaceContainerHigh; titleButtonFgOver = surfaceText;
    trayCounterBg = primary; layerBg = "#0000007f";
    boxBg = surfaceContainer; boxTextFg = surfaceText; boxTextFgGood = primary; boxTextFgError = error;
    boxTitleFg = surfaceText; boxSearchBg = surfaceContainer;
    checkboxFg = outline; sliderBgInactive = outlineVariant; sliderBgActive = primary;
    filterInputBorderFg = primary; filterInputActiveBg = surfaceContainerHigh; filterInputInactiveBg = surfaceContainer;
    contactsBg = background; contactsBgOver = surfaceContainer; contactsNameFg = surfaceText;
    contactsStatusFg = surfaceVariantText; contactsStatusFgOver = surfaceVariantText; contactsStatusFgOnline = primary;
    dialogsMenuIconFg = surfaceVariantText; dialogsMenuIconFgOver = surfaceText;
    dialogsBg = surfaceContainerLow; dialogsNameFg = surfaceText; dialogsChatIconFg = surfaceText;
    dialogsDateFg = outline; dialogsTextFg = surfaceVariantText; dialogsTextFgService = secondary;
    dialogsDraftFg = error; dialogsSentIconFg = primary;
    dialogsUnreadBg = primary; dialogsUnreadBgMuted = outline; dialogsUnreadFg = primaryText;
    dialogsBgOver = surfaceContainer; dialogsNameFgOver = surfaceText; dialogsDateFgOver = outline;
    dialogsTextFgOver = surfaceVariantText; dialogsSentIconFgOver = primary;
    dialogsBgActive = primaryContainer; dialogsNameFgActive = onPrimaryContainer; dialogsDateFgActive = onPrimaryContainer;
    dialogsTextFgActive = onPrimaryContainer; dialogsSentIconFgActive = onPrimaryContainer;
    dialogsUnreadBgActive = onPrimaryContainer; dialogsUnreadFgActive = primaryContainer;
    sideBarBg = surfaceContainerLowest; sideBarBgActive = surfaceContainer; sideBarBgRipple = surfaceContainerHigh;
    sideBarTextFg = surfaceVariantText; sideBarTextFgActive = primary;
    sideBarIconFg = surfaceVariantText; sideBarIconFgActive = primary;
    sideBarBadgeBg = primary; sideBarBadgeFg = primaryText;
    historyTextInFg = surfaceText; historyTextOutFg = onPrimaryContainer;
    historyCaptionInFg = surfaceText; historyCaptionOutFg = onPrimaryContainer;
    historyLinkInFg = tertiary; historyLinkOutFg = tertiary;
    historyFileNameInFg = surfaceText; historyFileNameOutFg = onPrimaryContainer;
    historyOutIconFg = primary; historyIconFgInverted = primaryText;
    msgInBg = surfaceContainerHigh; msgInBgSelected = surfaceContainerHighest;
    msgOutBg = primaryContainer; msgOutBgSelected = "${primary}66";
    msgInShadow = "#00000000"; msgInShadowSelected = "#00000000";
    msgOutShadow = "#00000000"; msgOutShadowSelected = "#00000000";
    msgInServiceFg = primary; msgInServiceFgSelected = primary;
    msgOutServiceFg = tertiary; msgOutServiceFgSelected = tertiary;
    msgInDateFg = outline; msgInDateFgSelected = surfaceVariantText;
    msgOutDateFg = surfaceVariantText; msgOutDateFgSelected = onPrimaryContainer;
    msgServiceBg = "${surfaceContainerHighest}cc"; msgServiceFg = surfaceText;
    historyComposeAreaBg = surfaceContainerLow; historyComposeAreaFg = surfaceText;
    historyComposeAreaFgService = surfaceVariantText;
    historyComposeIconFg = surfaceVariantText; historyComposeIconFgOver = surfaceText;
    historySendIconFg = primary; historySendIconFgOver = tertiary;
    historyPinnedBg = surfaceContainerLow; historyReplyBg = surfaceContainerLow;
    historyReplyIconFg = primary; historyReplyCancelFg = outline;
    historyToDownBg = surfaceContainerHigh; historyToDownBgOver = surfaceContainerHighest;
    historyToDownFg = surfaceVariantText; historyToDownFgOver = surfaceText; historyToDownShadow = "#00000040";
    emojiPanBg = surfaceContainer; emojiPanCategories = surfaceContainerLow;
    emojiPanHeaderFg = surfaceVariantText; emojiPanHeaderBg = "${surfaceContainer}f2";
    introBg = background; introTitleFg = surfaceText; introDescriptionFg = surfaceVariantText; introErrorFg = error;
  };
  file = builtins.concatStringsSep "\n" (map (k: "${k}: ${colors.${k}};") (builtins.attrNames colors));
in
runCommand "purple.tdesktop-theme" { nativeBuildInputs = [ zip imagemagick ]; } ''
  mkdir t && cd t
  cat > colors.tdesktop-theme <<'EOF'
  ${file}
  EOF
  # Plain chat background in the palette's darkest shade instead of Telegram's pattern.
  magick -size 64x64 xc:'${p.surfaceContainerLowest}' tiled.png
  zip -q -X $out colors.tdesktop-theme tiled.png
''
