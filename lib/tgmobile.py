"""Builds the Telegram Android theme from Telegram's own night theme (GPL)."""
import colorsys, os, re, sys
H = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ACC, ON, TXT, DIM = "ffafc1d2", "ff202124", "ffe9e9eb", "ffafb0b4"
K = [(0, 31), (24, 33), (30, 40), (35, 40), (45, 51), (60, 65), (85, 95), (110, 150), (125, 165), (150, 178), (200, 207), (255, 244)]
def lift(v):
    for (a, x), (b, y) in zip(K, K[1:]):
        if a <= v <= b: return round(x + (y - x) * (v - a) / (b - a))
KEEP = re.compile(r"^(avatar_(back|name)|stories|premium|statisticChartLine|color_|gift|voip|key_stars|chat_attach\w+Background|code_)")
d = {}
for l in open(H + "/apps/telegram/base-night.attheme", "rb").read().split(b"WPS")[0].decode().splitlines():
    if "=" not in l: continue
    k, v = l.split("=", 1); v = v.strip()
    n = (int(v[1:], 16) | (0xff000000 if len(v) == 7 else 0)) if v[0] == "#" else int(v) & 0xffffffff
    if k in ("avatar_actionBarSelectorGreen", "chat_emojiPanelBadgeBackground"): continue
    h = f"{n:08x}"; a, r, g, b = (int(h[i:i+2], 16) for i in (0, 2, 4, 6)); hue, s, val = colorsys.rgb_to_hsv(r/255, g/255, b/255); hue *= 360
    if KEEP.match(k): pass
    elif max(r, g, b) - min(r, g, b) < 26 or s < .16:
        if a == 255: x = lift(round((r + g + b) / 3)); h = f"ff{x:02x}{min(255, x+1):02x}{min(255, x+3):02x}"
    elif 170 <= hue <= 290: h = f"{a:02x}" + ("46525e" if val < .55 else "afc1d2")
    elif hue < 20 or hue > 330: h = f"{a:02x}e6a5a1"
    elif hue < 70: h = f"{a:02x}dcc49a"
    else: h = f"{a:02x}b3c9ab"
    d[k] = h
def put(c, names):
    for n in names.split(): d[n] = c
# surfaces
put("ff1f2022", "windowBackgroundWhite actionBarDefault actionBarDefaultArchived windowBackgroundGray chat_wallpaper iv_background iv_navigationBackground graySection windowBackgroundGrayShadow avatar_backgroundActionBarBlue")
d.update(windowBackgroundWhite="ff28292c", windowBackgroundGray="ff1f2022", chat_wallpaper="ff1c1d1f", divider="ff303236")
put("ff28292c", "chat_messagePanelBackground chat_emojiPanelBackground chat_topPanelBackground inappPlayerBackground chats_menuBackground chat_goDownButton chat_compact_background glass_targetMainTabs glass_targetMainTopPanel")
put("ff303236", "dialogBackground actionBarDefaultSubmenuBackground player_background location_actionBackground dialogGiftsBackground")
put("ff3a3c40", "dialogBackgroundGray dialogSearchBackground chat_emojiSearchBackground groupcreate_spanBackground location_actionPressedBackground buttonNeutral chat_botKeyboardButtonBackground dialog_inlineProgressBackground sharedMedia_photoPlaceholder")
# message bubbles
put("ff303236", "chat_inBubble"); put("ff45505b", "chat_outBubble chat_outBubbleGradient chat_outBubbleGradient2 chat_outBubbleGradient3")
put("ff414b55", "chat_inBubbleSelected"); put("ff566370", "chat_outBubbleSelected"); put("00000000", "chat_inBubbleShadow chat_outBubbleShadow")
put(TXT, "chat_messageTextIn chat_messageTextOut")
for k in list(d):
    if re.match(r"chat_out.*(Time|Info|Duration|Perfomer|Phone|MediaMessage|Views|Menu|SentCheck|SentClock).*", k) and "Name" not in k and "compact" not in k: d[k] = "ffc3ccd5"
put("ffc3ccd5", "chat_outAdminText chat_outAdminSelectedText chat_outSentCheckReadSelected")
# dark text and icons on mist blue
put(ACC, "chats_actionBackground chats_unreadCounter dialogFloatingButton featuredStickers_addButton featuredStickers_addButton2 dialogCheckboxSquareBackground dialogRadioBackgroundChecked checkbox chat_attachCheckBoxBackground switch2TrackChecked chats_tabUnreadActiveBackground windowBackgroundWhiteBlueText6 windowBackgroundWhiteBlueButton windowBackgroundWhiteBlueIcon dialogInputFieldActivated chat_inAudioSeekbarFill chat_messagePanelCursor chat_outTextSelectionCursor profile_tabSelectedText profile_tabSelectedLine chat_emojiPanelStickerSetNameHighlight chat_emojiPanelNewTrending featuredStickers_unread featuredStickers_removeButtonText location_sendLocationText location_actionActiveIcon changephoneinfo_image2 login_progressOuter chat_editMediaButton iv_ab_progress topics_unreadCounter glass_tabSelected glass_tabSelectedText chat_outReplyLine2 chat_outQuote chat_tagAdmin botKeyboard_button_primary telegram_color_dialogsLogo telegram_color telegram_color_text chat_outSpokenWord chat_inReactionButtonBackground chat_outReactionButtonBackground chats_archivePullDownBackgroundActive chat_msgIvButtonDefaultOutText chat_msgIvButtonDefaultInlineOutText chats_menuItemCheck chat_messagePanelSend chat_messagePanelVoiceBackground chat_recordedVoiceBackground chats_archiveBackground windowBackgroundChecked passport_authorizeBackground location_sendLocationBackground returnToCallBackground chat_inContactBackground chat_inLoader")
put("ffc2d1df", "featuredStickers_addButtonPressed chats_actionPressedBackground passport_authorizeBackgroundSelected chat_recordedVoiceDarkerBackground")
put(ON, "chats_actionIcon chats_unreadCounterText chats_verifiedCheck chats_mentionIcon chats_archiveIcon chats_archiveText dialogFloatingIcon featuredStickers_buttonText featuredStickers_buttonProgress dialogCheckboxSquareCheck dialogRoundCheckBoxCheck checkboxSquareCheck checkboxCheck chat_attachCheckBoxCheck picker_badgeText chat_goDownButtonCounter chat_messagePanelVoicePressed chat_messagePanelVoiceDuration chat_recordedVoicePlayPause chat_recordedVoiceProgressInner chat_inReactionButtonTextSelected chat_outReactionButtonTextSelected passport_authorizeText location_sendLocationIcon location_sendLiveLocationIcon returnToCallText windowBackgroundCheckText profile_verifiedCheck chat_msgIvButtonPrimaryInText chat_msgIvButtonPrimaryOutText contacts_inviteText files_folderIcon chat_inContactIcon chat_outContactIcon chat_outLocationIcon chat_inLocationIcon chat_inMediaIcon chat_inMediaIconSelected chat_inFileProgress chat_inFileProgressSelected chat_outMediaIcon chat_outMediaIconSelected chat_messagePanelVoiceDelete switchTrackBlueThumbChecked chats_sentErrorIcon chat_sentErrorIcon")
put(ACC, "chat_inMediaIconBackground chat_outLoader chat_outLoaderSelected chat_inLoaderSelected chat_outContactBackground chat_inLocationBackground switchTrackBlueChecked")
d.pop("chat_inMediaIconBackground"); put(TXT, "chat_inFileProgress chat_inFileProgressSelected chat_outFileProgress")
put("66202124", "chat_recordedVoiceProgress"); put(ON, "chat_messagePanelVoiceDelete"); d["chat_messagePanelVoiceDelete"] = DIM
# reactions, light defaults, tables
put(TXT, "buttonNeutralText chat_inReactionButtonText chat_outReactionButtonText location_actionIcon chat_msgIvButtonDefaultInText dialogTextBlack glass_tabUnselected")
put(DIM, "dialogEmptyImage dialogEmptyText dialogGiftsTabText pollCreateIcons chats_date_bold chats_nameMessageArchived_threeLines chat_attachPermissionText chat_attachPermissionImage chat_emojiPanelStickerSetName chat_emojiPanelStickerSetNameIcon windowBackgroundWhiteGrayText7 dialog_inlineProgress actionBarDefaultSearchArchivedPlaceholder sessions_devicesImage chat_inArticleDetailsArrow chat_outArticleDetailsArrow")
put("ff6b6e74", "chats_tabUnreadUnactiveBackground topics_unreadCounterMuted returnToCallMutedBackground checkboxDisabled chats_unreadCounterMuted statisticChartLineEmpty")
d["chats_unreadCounterMuted"] = "ff8a8d93"
put("ff3a3c40", "chat_msgIvButtonDefaultIn chat_msgIvButtonDefaultInPressed chat_inTableBackground chat_inArticleCodeBackground chat_inArticleCodeScrollbarBackground")
put("ff55585e", "chat_inTableBorder chat_inDivider chat_inArticleCodeScrollbar chat_inArticleDetailsLine contextProgressInner2 contextProgressInner3 contextProgressInner4 login_progressInner")
put("ff505c68", "chat_msgIvButtonDefaultOut chat_msgIvButtonDefaultOutPressed chat_msgIvButtonDefaultInlineOut chat_msgIvButtonDefaultInlineOutPressed chat_msgIvButtonDangerOut chat_msgIvButtonDangerOutPressed chat_msgIvButtonSuccessOut chat_msgIvButtonSuccessOutPressed chat_outTableBackground chat_outArticleCodeScrollbarBackground")
put("ff6f7f8e", "chat_outTableBorder chat_outDivider chat_outArticleCodeScrollbar chat_outArticleDetailsLine")
put("ff4a3a3a", "chat_msgIvButtonDangerIn chat_msgIvButtonDangerInPressed"); put("ff3a443a", "chat_msgIvButtonSuccessIn chat_msgIvButtonSuccessInPressed")
put("ffe6a5a1", "dialogSwipeRemove dialogReactionMentionBackground fill_RedNormal chats_sentError chat_attachPermissionMark chat_inPollWrongAnswer chat_outPollWrongAnswer calls_callReceivedRedIcon chat_msgIvButtonDangerOutText switch2Track botKeyboard_button_danger")
put("ffb3c9ab", "chat_inPollCorrectAnswer chat_outPollCorrectAnswer chat_inDownCall contacts_inviteBackground location_sendLiveLocationBackground location_sendLiveLocationText chat_msgIvButtonSuccessOutText botKeyboard_button_success chat_inPsaNameText chat_outPsaNameText")
put("ffcbb6d0", "chat_tagCreator"); put("ffafc1d2", "avatar_backgroundSaved"); put("ff7f94a8", "avatar_background2Saved")
known = set(open(H + "/apps/telegram/android-keys.txt").read().split()); bad = [k for k in d if k not in known]
for k in bad: d.pop(k)
open(H + "/apps/telegram/Noir.attheme", "w").write("".join(f"{k}=#{v}\n" for k, v in sorted(d.items())))
def L(h):
    c = [int(h[i:i+2], 16) / 255 for i in (2, 4, 6)]; c = [x/12.92 if x <= .03928 else ((x+.055)/1.055)**2.4 for x in c]; return .2126*c[0] + .7152*c[1] + .0722*c[2]
def cr(a, b): a, b = sorted((L(a), L(b))); return (b + .05) / (a + .05)
pairs = [l.split() for l in """chats_name windowBackgroundWhite|chats_message windowBackgroundWhite|chats_date windowBackgroundWhite|chats_unreadCounterText chats_unreadCounter|chats_unreadCounterText chats_unreadCounterMuted|chats_actionIcon chats_actionBackground|actionBarDefaultTitle actionBarDefault|actionBarTabActiveText actionBarDefault|actionBarTabUnactiveText actionBarDefault|chat_messageTextIn chat_inBubble|chat_messageTextOut chat_outBubble|chat_inTimeText chat_inBubble|chat_outTimeText chat_outBubble|chat_messageLinkIn chat_inBubble|chat_messageLinkOut chat_outBubble|chat_inReplyNameText chat_inBubble|chat_outReplyNameText chat_outBubble|chat_inFileInfoText chat_inBubble|chat_outFileInfoText chat_outBubble|chat_messagePanelText chat_messagePanelBackground|chat_messagePanelSend chat_messagePanelBackground|dialogTextBlack dialogBackground|dialogTextGray dialogBackground|dialogTextBlue dialogBackground|windowBackgroundWhiteBlackText windowBackgroundWhite|windowBackgroundWhiteGrayText3 windowBackgroundWhite|windowBackgroundWhiteBlueHeader windowBackgroundWhite|key_graySectionText graySection|chats_menuItemText chats_menuBackground|featuredStickers_buttonText featuredStickers_addButton|chat_goDownButtonCounter chat_goDownButtonCounterBackground|text_RedRegular windowBackgroundWhite|chat_inMediaIcon chat_inLoader|chat_outMediaIcon chat_outLoader|chat_messagePanelVoicePressed chat_messagePanelVoiceBackground|glass_tabUnselected glass_targetMainTabs|chats_menuPhoneCats chats_menuBackground|chat_inAudioDurationText chat_inBubble""".split("|")]
low = [(a, b, round(cr(d[a], d[b]), 1)) for a, b in pairs if cr(d[a], d[b]) < 3.5]
print(len(d), "colors; unknown names dropped:", bad, "\nlow contrast:", low)
print("bright blues left:", [k for k, v in d.items() if not KEEP.match(k) and int(v[6:], 16) - int(v[2:4], 16) > 70][:20])
