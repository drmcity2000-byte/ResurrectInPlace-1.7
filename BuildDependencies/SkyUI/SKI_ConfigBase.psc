scriptname SKI_ConfigBase extends SKI_QuestBase

; SkyUI SDK public interface, API Version 4.
int property OPTION_FLAG_NONE = 0x00 autoReadonly
int property OPTION_FLAG_DISABLED = 0x01 autoReadonly
int property OPTION_FLAG_HIDDEN = 0x02 autoReadonly
int property OPTION_FLAG_WITH_UNMAP = 0x04 autoReadonly
int property LEFT_TO_RIGHT = 1 autoReadonly
int property TOP_TO_BOTTOM = 2 autoReadonly
string property ModName auto
string[] property Pages auto
string property CurrentPage
    string function get()
        Guard()
        return ""
    endFunction
endProperty
event OnConfigInit()
    Guard()
endEvent
event OnConfigRegister()
    Guard()
endEvent
event OnConfigOpen()
    Guard()
endEvent
event OnConfigClose()
    Guard()
endEvent
event OnVersionUpdate(int aVersion)
    Guard()
endEvent
event OnPageReset(string a_page)
    Guard()
endEvent
event OnOptionHighlight(int a_option)
    Guard()
endEvent
event OnOptionSelect(int a_option)
    Guard()
endEvent
event OnOptionDefault(int a_option)
    Guard()
endEvent
event OnOptionSliderOpen(int a_option)
    Guard()
endEvent
event OnOptionSliderAccept(int a_option, float a_value)
    Guard()
endEvent
event OnOptionMenuOpen(int a_option)
    Guard()
endEvent
event OnOptionMenuAccept(int a_option, int a_index)
    Guard()
endEvent
event OnOptionColorOpen(int a_option)
    Guard()
endEvent
event OnOptionColorAccept(int a_option, int a_color)
    Guard()
endEvent
event OnOptionKeyMapChange(int a_option, int a_keyCode, string a_conflictControl, string a_conflictName)
    Guard()
endEvent
event OnOptionInputOpen(int a_option)
    Guard()
endEvent
event OnOptionInputAccept(int a_option, string a_input)
    Guard()
endEvent
int function GetVersion()
    Guard()
endFunction
string function GetCustomControl(int a_keyCode)
    Guard()
endFunction
function ForcePageReset()
    Guard()
endFunction
function SetTitleText(string a_text)
    Guard()
endFunction
function SetInfoText(string a_text)
    Guard()
endFunction
function SetCursorPosition(int a_position)
    Guard()
endFunction
function SetCursorFillMode(int a_fillMode)
    Guard()
endFunction
int function AddEmptyOption()
    Guard()
endFunction
int function AddHeaderOption(string a_text, int a_flags = 0)
    Guard()
endFunction
int function AddTextOption(string a_text, string a_value, int a_flags = 0)
    Guard()
endFunction
int function AddToggleOption(string a_text, bool a_checked, int a_flags = 0)
    Guard()
endFunction
int function AddSliderOption(string a_text, float a_value, string a_formatString = "{0}", int a_flags = 0)
    Guard()
endFunction
int function AddMenuOption(string a_text, string a_value, int a_flags = 0)
    Guard()
endFunction
int function AddColorOption(string a_text, int a_color, int a_flags = 0)
    Guard()
endFunction
int function AddKeyMapOption(string a_text, int a_keyCode, int a_flags = 0)
    Guard()
endFunction
int function AddInputOption(string a_text, string a_value, int a_flags = 0)
    Guard()
endFunction
function AddTextOptionST(string a_stateName, string a_text, string a_value, int a_flags = 0)
    Guard()
endFunction
function AddToggleOptionST(string a_stateName, string a_text, bool a_checked, int a_flags = 0)
    Guard()
endFunction
function AddSliderOptionST(string a_stateName, string a_text, float a_value, string a_formatString = "{0}", int a_flags = 0)
    Guard()
endFunction
function AddMenuOptionST(string a_stateName, string a_text, string a_value, int a_flags = 0)
    Guard()
endFunction
function AddColorOptionST(string a_stateName, string a_text, int a_color, int a_flags = 0)
    Guard()
endFunction
function AddKeyMapOptionST(string a_stateName, string a_text, int a_keyCode, int a_flags = 0)
    Guard()
endFunction
function AddInputOptionST(string a_stateName, string a_text, string a_value, int a_flags = 0)
    Guard()
endFunction
function LoadCustomContent(string a_source, float a_x = 0.0, float a_y = 0.0)
    Guard()
endFunction
function UnloadCustomContent()
    Guard()
endFunction
function SetOptionFlags(int a_option, int a_flags, bool a_noUpdate = false)
    Guard()
endFunction
function SetTextOptionValue(int a_option, string a_value, bool a_noUpdate = false)
    Guard()
endFunction
function SetToggleOptionValue(int a_option, bool a_checked, bool a_noUpdate = false)
    Guard()
endFunction
function SetSliderOptionValue(int a_option, float a_value, string a_formatString = "{0}", bool a_noUpdate = false)
    Guard()
endFunction
function SetMenuOptionValue(int a_option, string a_value, bool a_noUpdate = false)
    Guard()
endFunction
function SetColorOptionValue(int a_option, int a_color, bool a_noUpdate = false)
    Guard()
endFunction
function SetKeyMapOptionValue(int a_option, int a_keyCode, bool a_noUpdate = false)
    Guard()
endFunction
function SetInputOptionValue(int a_option, string a_value, bool a_noUpdate = false)
    Guard()
endFunction
function SetSliderDialogStartValue(float a_value)
    Guard()
endFunction
function SetSliderDialogDefaultValue(float a_value)
    Guard()
endFunction
function SetSliderDialogRange(float a_minValue, float a_maxValue)
    Guard()
endFunction
function SetSliderDialogInterval(float a_value)
    Guard()
endFunction
function SetMenuDialogStartIndex(int a_value)
    Guard()
endFunction
function SetMenuDialogDefaultIndex(int a_value)
    Guard()
endFunction
function SetMenuDialogOptions(string[] a_options)
    Guard()
endFunction
function SetColorDialogStartColor(int a_color)
    Guard()
endFunction
function SetColorDialogDefaultColor(int a_color)
    Guard()
endFunction
function SetInputDialogStartText(string a_text)
    Guard()
endFunction
bool function ShowMessage(string a_message, bool a_withCancel = true, string a_acceptLabel = "$Accept", string a_cancelLabel = "$Cancel")
    Guard()
endFunction
function Guard()
    Debug.MessageBox("SKI_ConfigBase: Don't recompile this script!")
endFunction
