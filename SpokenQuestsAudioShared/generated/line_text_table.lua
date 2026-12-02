if not VoiceOver or not VoiceOver.DataModules then return end
if not VoiceOver.Language or (VoiceOver.Language.GetTextLanguage and VoiceOver.Language:GetTextLanguage() or VoiceOver.Language:GetClientLanguage()) ~= "enUS" then return end
SpokenQuestsAudioShared.LineTextByFileName = {}
