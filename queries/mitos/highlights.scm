(identifier) @variable

((identifier) @function.builtin
  (#any-of? @function.builtin
    "assert" "collectgarbage" "elapsedTime" "error" "gcinfo" "getfenv" "getmetatable" "ipairs"
    "loadstring" "next" "newproxy" "pairs" "pcall" "PluginManager" "print" "printidentity"
    "rawequal" "rawget" "rawlen" "rawset" "require" "select" "setfenv" "setmetatable" "spawn" "tick"
    "time" "tonumber" "tostring" "type" "typeof" "unpack" "UserSettings" "version" "warn" "xpcall")
  (#is-not? local))

((identifier) @variable.builtin
  (#any-of? @variable.builtin "_VERSION" "game" "plugin" "script" "shared" "workspace")
  (#is-not? local))

((identifier) @namespace.builtin
  (#any-of? @namespace.builtin
    "_G" "bit32" "buffer" "coroutine" "debug" "math" "os" "string" "table" "task" "utf8" "vector")
  (#is-not? local))

((identifier) @variable.builtin
  (#eq? @variable.builtin "self"))

(line_comment) @comment.line

(block_comment) @comment.block

((line_comment) @comment.line.documentation
  (#match? @comment.line.documentation "^---"))

[
  (quoted_string)
  (long_string)
  (interpolation_content)
] @string

[
  (unicode_escape)
  (decimal_escape)
  (hex_escape)
  (whitespace_escape)
  (simple_escape)
] @constant.character.escape

(number) @constant.numeric.integer

((number) @constant.numeric.float
  (#match? @constant.numeric.float "^[0-9_]*[.]|^[0-9][0-9_]*[eE]"))

[
  (boolean)
  (boolean_type)
] @constant.builtin.boolean

[
  (nil)
  (nil_type)
] @constant.builtin

(variadic_type_pack
  "..." @punctuation.special)

(generic_type_pack
  "..." @punctuation.special)

(generic_type_pack_definition
  "..." @punctuation.special)

(vararg_expression) @variable.builtin

(variadic_parameter
  "..." @variable.builtin)

(attribute
  name: (identifier) @attribute)

(parameterized_attribute
  name: (identifier) @attribute)

[
  (break_statement)
  (continue_statement)
] @keyword.control

"return" @keyword.control.return

[
  "if"
  "elseif"
  "else"
  "then"
] @keyword.control.conditional

[
  "while"
  "repeat"
  "until"
  "for"
] @keyword.control.repeat

[
  "do"
  "end"
] @keyword

(function_body
  "end" @keyword.function)

(while_statement
  [
    "do"
    "end"
  ] @keyword.control.repeat)

(numeric_for_statement
  [
    "do"
    "end"
  ] @keyword.control.repeat)

(generic_for_statement
  [
    "do"
    "end"
  ] @keyword.control.repeat)

(if_statement
  "end" @keyword.control.conditional)

"function" @keyword.function

"type" @keyword.storage.type

[
  "in"
  "and"
  "or"
  "not"
] @keyword.operator

(typeof_type
  "typeof" @keyword.operator)

[
  (access_qualifier)
  "local"
  "const"
  "export"
  "declare"
  "extern"
  "class"
  "open"
  "public"
  "private"
  "extends"
  "with"
] @keyword.storage.modifier

[
  "+"
  "-"
  "*"
  "/"
  "//"
  "%"
  "^"
  "#"
  "=="
  "~="
  "<"
  "<="
  ">"
  ">="
  ".."
  "="
  "+="
  "-="
  "*="
  "/="
  "//="
  "%="
  "^="
  "..="
  "::"
  "->"
  "|"
  "&"
  "?"
] @operator

[
  ","
  ";"
  "."
  ":"
] @punctuation.delimiter

[
  "("
  ")"
  "["
  "]"
  "{"
  "}"
  "<<"
  ">>"
] @punctuation.bracket

(generic_definition_list
  [
    "<"
    ">"
  ] @punctuation.bracket)

(generic_parameter_list
  [
    "<"
    ">"
  ] @punctuation.bracket)

(type_reference
  [
    "<"
    ">"
  ] @punctuation.bracket)

(unicode_escape
  "{" @punctuation.special
  (escape_codepoint) @constant.numeric.integer
  "}" @punctuation.special)

(interpolated_string
  [
    "`"
    "{"
    "}"
  ] @punctuation.special)

(table_constructor
  [
    "{"
    "}"
  ] @constructor)

(binding
  name: (identifier) @variable.definition)

(local_declaration
  bindings: (binding_list
    .
    (binding
      name: (identifier) @namespace.definition) .)
  values: (expression_list
    .
    (method_call_expression
      receiver: (identifier) @variable.builtin
      method: (identifier) @function.builtin) .)
  (#eq? @variable.builtin "game")
  (#eq? @function.builtin "GetService"))

(const_declaration
  bindings: (binding_list
    (binding
      name: (identifier) @constant.definition)))

(_
  "const"
  binding: (binding
    name: (identifier) @constant.definition)
  condition: (_))

(parameter
  name: (identifier) @variable.parameter.definition)

((binding
  name: (identifier) @comment.unused)
  (#match? @comment.unused "^_"))

((parameter
  name: (identifier) @comment.unused)
  (#match? @comment.unused "^_"))

(global_function_declaration
  parameters: (parameter_list
    (parameter
      name: (identifier) @variable.parameter.declaration)))

(extern_method
  parameters: (parameter_list
    (parameter
      name: (identifier) @variable.parameter.declaration)))

(function_type_parameter
  name: (identifier) @variable.parameter.declaration)

(function_declaration
  name: (function_name
    .
    name: (identifier) @function.definition .))

(function_declaration
  "export"
  name: (function_name
    .
    name: (identifier) @function.public.definition .))

(function_name
  field: (identifier) @variable.other.member)

(function_name
  field: (identifier) @function.definition .)

(function_name
  method: (identifier) @function.method.definition)

(local_function_declaration
  name: (identifier) @function.definition)

(const_function_declaration
  name: (identifier) @function.definition)

(type_function_declaration
  name: (identifier) @type.definition)

(type_function_declaration
  "export"
  name: (identifier) @type.public.definition)

(global_function_declaration
  name: (identifier) @function.declaration)

(extern_method
  name: (identifier) @function.method.declaration)

(class_method
  name: (identifier) @function.method.definition)

(class_method
  "public"
  name: (identifier) @function.method.public.definition)

(class_method
  "private"
  name: (identifier) @function.method.private.definition)

((function_declaration
  attributes: (attributes
    [
      (attribute
        name: (identifier) @_attribute)
      (attribute
        (parameterized_attribute
          name: (identifier) @_attribute))
    ])
  name: (function_name
    (identifier) @function.deprecated.definition .))
  (#eq? @_attribute "deprecated"))

((function_declaration
  attributes: (attributes
    [
      (attribute
        name: (identifier) @_attribute)
      (attribute
        (parameterized_attribute
          name: (identifier) @_attribute))
    ])
  name: (function_name
    method: (identifier) @function.method.deprecated.definition))
  (#eq? @_attribute "deprecated"))

([
  (local_function_declaration
    attributes: (attributes
      [
        (attribute
          name: (identifier) @_attribute)
        (attribute
          (parameterized_attribute
            name: (identifier) @_attribute))
      ])
    name: (identifier) @function.deprecated.definition)
  (const_function_declaration
    attributes: (attributes
      [
        (attribute
          name: (identifier) @_attribute)
        (attribute
          (parameterized_attribute
            name: (identifier) @_attribute))
      ])
    name: (identifier) @function.deprecated.definition)
]
  (#eq? @_attribute "deprecated"))

((global_function_declaration
  attributes: (attributes
    [
      (attribute
        name: (identifier) @_attribute)
      (attribute
        (parameterized_attribute
          name: (identifier) @_attribute))
    ])
  name: (identifier) @function.deprecated.declaration)
  (#eq? @_attribute "deprecated"))

(method_call_expression
  method: (identifier) @function.method.call)

(type_instantiation_expression
  function: (identifier) @function)

(field_expression
  field: (identifier) @variable.other.member)

(assignment_target_list
  [
    (identifier) @variable.modification
    (field_expression
      field: (identifier) @variable.other.member.modification)
  ])

(compound_assignment_statement
  left: [
    (identifier) @variable.modification
    (field_expression
      field: (identifier) @variable.other.member.modification)
  ])

(table_field
  key: (identifier) @variable.other.member.definition)

(table_field
  key: (identifier) @function.definition
  value: (function_expression))

(local_declaration
  bindings: (binding_list
    .
    (binding
      name: (identifier) @function.definition))
  values: (expression_list
    .
    (function_expression)))

(assignment_statement
  left: (assignment_target_list
    .
    [
      (identifier) @function.definition
      (field_expression
        field: (identifier) @function.definition)
    ])
  right: (expression_list
    .
    (function_expression)))

(call_expression
  function: [
    (identifier) @function.call
    (field_expression
      field: (identifier) @function.call)
  ]
  .
  [
    (line_comment)
    (block_comment)
  ]*
  .
  arguments: (arguments))

(call_expression
  function: [
    (identifier) @variable
    (field_expression
      field: (identifier) @variable.other.member)
  ]
  arguments: (arguments
    (string
      (MISSING long_string))))

(type_instantiation_expression
  function: (field_expression
    field: (identifier) @function))

(property_type
  name: (identifier) @variable.other.member.declaration)

(extern_property
  name: (identifier) @variable.other.member.declaration)

(property_type
  access: (access_qualifier
    "read")
  name: (identifier) @variable.other.member.readonly.declaration)

(extern_property
  access: (access_qualifier
    "read")
  name: (identifier) @variable.other.member.readonly.declaration)

(class_property
  name: (identifier) @variable.other.member.definition)

(class_property
  "public"
  name: (identifier) @variable.other.member.public.definition)

(class_property
  "private"
  name: (identifier) @variable.other.member.private.definition)

(type_alias_declaration
  name: (identifier) @type.alias.definition)

(type_alias_declaration
  "export"
  name: (identifier) @type.alias.public.definition)

(extern_type_declaration
  name: (identifier) @type.declaration)

(extern_type_declaration
  supertype: (identifier) @type)

(class_declaration
  name: (identifier) @type.class.definition)

(class_declaration
  "export"
  name: (identifier) @type.class.public.definition)

(class_reference
  module: (identifier) @namespace)

(class_reference
  name: (identifier) @type)

(type_reference
  module: (identifier) @namespace)

(type_reference
  name: (identifier) @type)

(generic_type_definition
  name: (identifier) @type.parameter.definition)

(generic_type_pack_definition
  name: (identifier) @type.parameter.definition)

(generic_type
  name: (identifier) @type.parameter)

(generic_type_pack
  name: (identifier) @type.parameter)

((type_reference
  name: (identifier) @type.builtin)
  (#any-of? @type.builtin
    "any" "boolean" "buffer" "class" "never" "nil" "number" "object" "string" "thread" "unknown"
    "vector"))

((call_expression
  function: (identifier) @function.builtin)
  (#any-of? @function.builtin
    "assert" "collectgarbage" "DebuggerManager" "delay" "elapsedTime" "error" "gcinfo" "getfenv"
    "getmetatable" "ipairs" "loadstring" "next" "newproxy" "pairs" "pcall" "PluginManager" "print"
    "printidentity" "rawequal" "rawget" "rawlen" "rawset" "require" "select" "setfenv"
    "setmetatable" "settings" "spawn" "stats" "tick" "time" "tonumber" "tostring" "type" "typeof"
    "unpack" "UserSettings" "version" "wait" "warn" "xpcall")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "bit32")
  (#any-of? @function.builtin
    "arshift" "lrotate" "lshift" "replace" "rrotate" "rshift" "btest" "bxor" "band" "bnot" "bor"
    "countlz" "countrz" "extract" "byteswap")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "coroutine")
  (#any-of? @function.builtin
    "close" "create" "finally" "isyieldable" "resume" "running" "status" "wrap" "yield")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "debug")
  (#any-of? @function.builtin
    "info" "traceback" "profilebegin" "profileend" "getmemorycategory" "resetmemorycategory"
    "setmemorycategory" "dumpcodesize")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "math")
  (#any-of? @function.builtin
    "abs" "acos" "asin" "atan" "atan2" "ceil" "clamp" "cos" "cosh" "deg" "exp" "floor" "fmod"
    "frexp" "isfinite" "isinf" "isnan" "ldexp" "lerp" "log" "log10" "map" "max" "min" "modf" "noise"
    "pow" "rad" "random" "randomseed" "round" "sign" "sin" "sinh" "sqrt" "tan" "tanh")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @constant.builtin)
  (#eq? @namespace.builtin "math")
  (#any-of? @constant.builtin "e" "huge" "nan" "phi" "pi" "sqrt2" "tau")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "os")
  (#any-of? @function.builtin "clock" "date" "difftime" "time")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "string")
  (#any-of? @function.builtin
    "byte" "char" "find" "format" "gmatch" "gsub" "len" "lower" "match" "pack" "packsize" "rep"
    "reverse" "split" "sub" "unpack" "upper")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "table")
  (#any-of? @function.builtin
    "create" "clear" "clone" "concat" "foreach" "foreachi" "find" "freeze" "getn" "insert"
    "isfrozen" "maxn" "move" "pack" "remove" "sort" "unpack")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "task")
  (#any-of? @function.builtin "cancel" "defer" "delay" "synchronize" "desynchronize" "spawn" "wait")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "utf8")
  (#any-of? @function.builtin
    "char" "codepoint" "codes" "graphemes" "len" "offset" "nfcnormalize" "nfdnormalize")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @constant.builtin)
  (#eq? @namespace.builtin "utf8")
  (#eq? @constant.builtin "charpattern")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "buffer")
  (#any-of? @function.builtin
    "create" "fromstring" "tostring" "len" "copy" "fill" "readbits" "writebits" "readi8" "readu8"
    "readi16" "readu16" "readi32" "readu32" "readf32" "readf64" "writei8" "writeu8" "writei16"
    "writeu16" "writei32" "writeu32" "writef32" "writef64" "readstring" "writestring"
    "readvectorf32x2" "readvectorf32x3" "writevectorf32x2" "writevectorf32x3")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "vector")
  (#any-of? @function.builtin
    "create" "magnitude" "normalize" "cross" "dot" "angle" "floor" "ceil" "abs" "sign" "clamp" "max"
    "min" "lerp")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @constant.builtin)
  (#eq? @namespace.builtin "vector")
  (#any-of? @constant.builtin "zero" "one")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "class")
  (#any-of? @function.builtin "isa" "classof")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "types")
  (#any-of? @function.builtin
    "singleton" "negationof" "unionof" "intersectionof" "newtable" "newfunction" "copy" "generic"
    "optional")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @constant.builtin)
  (#eq? @namespace.builtin "types")
  (#any-of? @constant.builtin "any" "unknown" "never" "boolean" "buffer" "number" "string" "thread")
  (#is-not? local))

([
  (field_expression
    table: (identifier) @namespace.builtin)
  (method_call_expression
    receiver: (identifier) @namespace.builtin)
]
  (#eq? @namespace.builtin "Content")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @function.builtin)
  (#eq? @namespace.builtin "Content")
  (#any-of? @function.builtin "fromUri" "fromAssetId" "fromObject")
  (#is-not? local))

((field_expression
  table: (identifier) @namespace.builtin
  field: (identifier) @constant.builtin)
  (#eq? @namespace.builtin "Content")
  (#eq? @constant.builtin "none")
  (#is-not? local))

((method_call_expression
  receiver: (identifier) @variable.builtin
  method: (identifier) @function.builtin
  arguments: (arguments
    (expression_list
      .
      (string
        (quoted_string) @string.special))))
  (#eq? @variable.builtin "game")
  (#eq? @function.builtin "GetService")
  (#is-not? local))

((call_expression
  function: (field_expression
    table: (identifier) @namespace.builtin
    field: (identifier) @function.builtin)
  arguments: (arguments
    (expression_list
      .
      (_)
      .
      (string
        (quoted_string
          (string_content) @string.regexp)))))
  (#eq? @namespace.builtin "string")
  (#any-of? @function.builtin "find" "match" "gmatch" "gsub")
  (#is-not? local))

((method_call_expression
  method: (identifier) @function.method.call
  arguments: (arguments
    (expression_list
      .
      (string
        (quoted_string
          (string_content) @string.regexp)))))
  (#any-of? @function.method.call "find" "match" "gmatch" "gsub"))

((method_call_expression
  method: (identifier) @function.method.call
  arguments: (arguments
    (string
      (quoted_string
        (string_content) @string.regexp))))
  (#any-of? @function.method.call "find" "match" "gmatch" "gsub"))

((line_comment) @keyword.directive
  (#match? @keyword.directive "^--!(strict|nonstrict|nocheck|native|nolint( .*)?|optimize [0-2])$"))

(ERROR) @error

; @generated by scripts/queries.nu; do not edit below.
; Source: Roblox/creator-docs 84ac14c1fd079053abef91d87f83041c509e2bfa 2026-12-16
((type_reference
  name: (identifier) @type.builtin)
  (#any-of? @type.builtin
    "Accessory" "AccessoryDescription" "Accoutrement" "Actor" "AdGui" "AdPortal" "AdReward"
    "AdService" "AdvancedDragger" "AirController" "AlignOrientation" "AlignPosition"
    "AnalyticsService" "AngularVelocity" "Animation" "AnimationClip" "AnimationClipProvider"
    "AnimationConstraint" "AnimationController" "AnimationNodeDefinition" "AnimationPlayer"
    "AnimationRigData" "AnimationTrack" "AnimationValueNodeDefinition"
    "AnimationValueOutputDefinition" "Animator" "ArcHandles" "AssetDeliveryProxy"
    "AssetPatchSettings" "AssetService" "Atmosphere" "AtmosphereSensor" "Attachment" "AudioAnalyzer"
    "AudioChannelMixer" "AudioChannelSplitter" "AudioChorus" "AudioCompressor" "AudioDeviceInput"
    "AudioDeviceOutput" "AudioDistortion" "AudioEcho" "AudioEmitter" "AudioEqualizer" "AudioFader"
    "AudioFilter" "AudioFlanger" "AudioGate" "AudioLimiter" "AudioListener" "AudioPages"
    "AudioPitchShifter" "AudioPlayer" "AudioRecorder" "AudioReverb" "AudioSearchParams"
    "AudioSpeechToText" "AudioStreamReader" "AudioStreamWriter" "AudioTextToSpeech" "AudioTremolo"
    "AvatarAccessoryRules" "AvatarAnimationRules" "AvatarBodyRules" "AvatarClothingRules"
    "AvatarCollisionRules" "AvatarCreationService" "AvatarEditorService" "AvatarRules" "Axes"
    "Backpack" "BackpackItem" "BadgeService" "BallSocketConstraint" "BanHistoryPages"
    "BaseCoreGuiConfiguration" "BasePart" "BasePlayerGui" "BaseRemoteEvent" "BaseScript" "BaseWrap"
    "Beam" "BevelMesh" "BillboardGui" "BinaryStringValue" "BindableEvent" "BindableFunction"
    "BlockMesh" "BloomEffect" "BlurEffect" "BodyAngularVelocity" "BodyColors" "BodyForce" "BodyGyro"
    "BodyMover" "BodyPartDescription" "BodyPosition" "BodyThrust" "BodyVelocity" "Bone" "BoolValue"
    "BoxHandleAdornment" "BrickColor" "BrickColorValue" "BrowserService" "BubbleChatConfiguration"
    "BubbleChatMessageProperties" "BuoyancySensor" "CFrame" "CFrameValue" "CacheableContentProvider"
    "Camera" "CanvasGroup" "Capture" "CaptureService" "CapturesPages" "CapturesViewConfiguration"
    "CatalogPages" "CatalogSearchParams" "ChangeHistoryService" "ChannelTabsConfiguration"
    "CharacterAppearance" "CharacterMesh" "Chat" "ChatInputBarConfiguration"
    "ChatWindowConfiguration" "ChatWindowMessageProperties" "ChorusSoundEffect" "ClickDetector"
    "ClientReplicator" "ClimbController" "Clothing" "Clouds" "ClusterPacketCache" "Collection"
    "CollectionService" "Color3" "Color3Value" "ColorCorrectionEffect" "ColorGradingEffect"
    "ColorSequence" "ColorSequenceKeypoint" "CommerceService" "CompositeValueCurve"
    "CompressorSoundEffect" "ConeHandleAdornment" "ConfigService" "ConfigSnapshot" "Configuration"
    "ConfigureServerService" "Constraint" "Content" "ContentProvider" "ContextActionService"
    "Controller" "ControllerBase" "ControllerManager" "ControllerPartSensor" "ControllerSensor"
    "ControllerService" "CookiesService" "CoreGui" "CoreGuiConfiguration" "CornerWedgePart"
    "CreatorStoreService" "CurveAnimation" "CustomEvent" "CustomEventReceiver" "CustomLog"
    "CylinderHandleAdornment" "CylinderMesh" "CylindricalConstraint" "DataModel" "DataModelMesh"
    "DataStore" "DataStoreGetOptions" "DataStoreIncrementOptions" "DataStoreInfo" "DataStoreKey"
    "DataStoreKeyInfo" "DataStoreKeyPages" "DataStoreListingPages" "DataStoreObjectVersionInfo"
    "DataStoreOptions" "DataStorePages" "DataStoreService" "DataStoreSetOptions"
    "DataStoreVersionPages" "DateTime" "Debris" "DebugSettings" "Decal" "DepthOfFieldEffect"
    "Dialog" "DialogChoice" "DigitsRigDescription" "DistortionSoundEffect" "DockWidgetPluginGui"
    "DockWidgetPluginGuiInfo" "DoubleConstrainedValue" "DraftsService" "DragDetector" "Dragger"
    "DraggerService" "DynamicRotate" "EchoSoundEffect" "EditableImage" "EditableMesh"
    "EncodingService" "Enum" "EnumItem" "Enums" "EqualizerSoundEffect" "EulerRotationCurve"
    "ExperienceInviteOptions" "ExperienceNotificationService" "Explosion" "FaceControls"
    "FaceInstance" "Faces" "Feature" "File" "FileMesh" "Fire" "Flag" "FlagStand" "FlagStandService"
    "FlangeSoundEffect" "FloatCurve" "FloatCurveKey" "FloorWire" "FluidForceSensor" "Folder" "Font"
    "ForceField" "FormFactorPart" "Frame" "FriendPages" "FriendService" "FunctionalTest"
    "GamePassService" "GameSettings" "GamepadService" "GeneratedFolder" "GenerationService"
    "GenericSettings" "Geometry" "GeometryService" "GetTextBoundsParams" "GlobalDataStore"
    "GlobalSettings" "Glue" "GroundController" "GroupService" "GuiBase" "GuiBase2d" "GuiBase3d"
    "GuiButton" "GuiLabel" "GuiMain" "GuiObject" "GuiService" "GuidRegistryService"
    "HSRDataContentProvider" "HandleAdornment" "Handles" "HandlesBase" "HapticEffect"
    "HapticService" "Hat" "HeapProfilerService" "HeightmapImporterService"
    "HiddenSurfaceRemovalAsset" "Highlight" "HingeConstraint" "Hint" "Hole" "Hopper" "HopperBin"
    "HttpService" "Humanoid" "HumanoidController" "HumanoidDescription" "HumanoidRigDescription"
    "IKControl" "ILegacyStudioBridge" "ImageButton" "ImageHandleAdornment" "ImageLabel"
    "IncrementalPatchBuilder" "InputAction" "InputActionLabel" "InputBinding" "InputContext"
    "InputObject" "InsertService" "Instance" "InstanceAdornment" "InstanceFileSyncService"
    "InstanceHandle" "IntConstrainedValue" "IntValue" "IntegrityService" "IntersectOperation"
    "InventoryPages" "JointInstance" "JointsService" "KeyboardService" "Keyframe" "KeyframeMarker"
    "KeyframeSequence" "KeyframeSequenceProvider" "LayerCollector" "Light" "Lighting" "LineForce"
    "LineHandleAdornment" "LinearVelocity" "LocalScript" "LocalizationService" "LocalizationTable"
    "LogService" "Logger" "LoginService" "LuaSettings" "LuaSourceContainer" "LuaWebService"
    "MLService" "MLSession" "MakeupDescription" "ManualGlue" "ManualSurfaceJointInstance"
    "ManualWeld" "MarkerCurve" "MarketplaceService" "MatchmakingService" "MaterialService"
    "MaterialVariant" "MemStorageConnection" "MemoryStoreHashMap" "MemoryStoreHashMapPages"
    "MemoryStoreQueue" "MemoryStoreService" "MemoryStoreSortedMap" "MeshContentProvider" "MeshPart"
    "Message" "MessagingService" "Model" "ModerationService" "ModuleScript" "Motor" "Motor6D"
    "MotorFeature" "Mouse" "MouseService" "NegateOperation" "NetworkClient" "NetworkMarker"
    "NetworkPeer" "NetworkReplicator" "NetworkServer" "NetworkSettings" "NoCollisionConstraint"
    "NumberPose" "NumberRange" "NumberSequence" "NumberSequenceKeypoint" "NumberValue" "Object"
    "ObjectValue" "OpenCloudApiV1" "OpenCloudService" "OrderedDataStore" "OutfitPages"
    "OverlapParams" "PVAdornment" "PVInstance" "PackageLink" "PackageService" "Pages" "Pants" "Part"
    "PartAdornment" "PartOperation" "PartOperationAsset" "ParticleEmitter" "ParticleEmitter2D"
    "Path" "Path2D" "Path2DControlPoint" "PathWaypoint" "PathfindingLink" "PathfindingModifier"
    "PathfindingService" "PhysicalProperties" "PhysicsService" "PhysicsSettings"
    "PitchShiftSoundEffect" "PlaceSettings" "Plane" "PlaneConstraint" "Platform" "Player"
    "PlayerGui" "PlayerListConfiguration" "PlayerMouse" "PlayerScripts" "PlayerViewService"
    "Players" "Plugin" "PluginAction" "PluginCapabilities" "PluginConnection"
    "PluginConnectionService" "PluginDebugService" "PluginDragEvent" "PluginGui" "PluginGuiService"
    "PluginManagementService" "PluginManager" "PluginManagerInterface" "PluginMenu" "PluginMouse"
    "PluginService" "PluginToolbar" "PluginToolbarButton" "PointLight" "PointsService"
    "PolicyService" "Pose" "PoseBase" "PostEffect" "PrismaticConstraint" "ProceduralModel"
    "ProcessInstancePhysicsService" "ProximityPrompt" "ProximityPromptService" "PublishService"
    "PyramidHandleAdornment" "RBXScriptConnection" "RBXScriptSignal" "Random" "Ray" "RayValue"
    "RaycastParams" "RaycastResult" "RecommendationPages" "RecommendationService" "Rect"
    "ReflectionMetadata" "ReflectionMetadataCallbacks" "ReflectionMetadataClass"
    "ReflectionMetadataClasses" "ReflectionMetadataEnum" "ReflectionMetadataEnumItem"
    "ReflectionMetadataEnums" "ReflectionMetadataEvents" "ReflectionMetadataFunctions"
    "ReflectionMetadataItem" "ReflectionMetadataMember" "ReflectionMetadataProperties"
    "ReflectionMetadataYieldFunctions" "ReflectionService" "Region3" "Region3int16"
    "RemoteCommandService" "RemoteDebuggerServer" "RemoteEvent" "RemoteFunction" "RenderSettings"
    "ReplicatedFirst" "ReplicatedStorage" "ReverbSoundEffect" "RigidConstraint" "RocketPropulsion"
    "RodConstraint" "RopeConstraint" "Rotate" "RotateP" "RotateV" "RotationCurve" "RotationCurveKey"
    "RunService" "RunningAverageItemDouble" "RunningAverageItemInt" "RunningAverageTimeIntervalItem"
    "SceneAnalysisService" "ScreenGui" "ScreenshotCapture" "ScreenshotHud" "Script" "ScriptContext"
    "ScriptDebuggerService" "ScriptDocument" "ScriptEditorService" "ScriptProfilerService"
    "ScriptService" "ScrollingFrame" "Seat" "Secret" "SecurityCapabilities" "Selection"
    "SelectionBox" "SelectionHighlightManager" "SelectionLasso" "SelectionPartLasso"
    "SelectionPointLasso" "SelectionSphere" "SelfViewConfiguration" "SensorBase"
    "SerializationService" "ServerReplicator" "ServerScriptService" "ServerStorage"
    "ServiceProvider" "SharedTable" "SharedTableRegistry" "Shirt" "ShirtGraphic"
    "SkateboardController" "SkateboardPlatform" "Skin" "Sky" "SlidingBallConstraint"
    "SlimContentProvider" "Smoke" "Snap" "SocialService" "SolidModelContentProvider" "Sound"
    "SoundEffect" "SoundGroup" "SoundService" "Sparkles" "SpawnLocation" "SpawnerService"
    "SpecialMesh" "SphereHandleAdornment" "SpotLight" "SpringConstraint" "StandalonePluginScripts"
    "StandardPages" "StarterCharacterScripts" "StarterGear" "StarterGui" "StarterPack"
    "StarterPlayer" "StarterPlayerScripts" "Stats" "StatsItem" "Status" "StopWatchReporter"
    "StringValue" "Studio" "StudioCaptureService" "StudioDeviceSimulatorService"
    "StudioScreenshotCapture" "StudioService" "StudioTestService" "StudioTheme" "StyleBase"
    "StyleDerive" "StyleLink" "StyleQuery" "StyleRule" "StyleSheet" "SunRaysEffect"
    "SurfaceAppearance" "SurfaceGui" "SurfaceGuiBase" "SurfaceLight" "SurfaceSelection"
    "SwimController" "TaskScheduler" "Team" "Teams" "TeleportAsyncResult" "TeleportOptions"
    "TeleportService" "Terrain" "TerrainDetail" "TerrainRegion" "TestCase" "TestExecutionContext"
    "TestFailure" "TestResult" "TestRunResult" "TestService" "TestSuite" "TextBox" "TextBoxService"
    "TextButton" "TextChannel" "TextChannelWindow" "TextChatCommand" "TextChatConfigurations"
    "TextChatMessage" "TextChatMessageProperties" "TextChatService" "TextFilterResult"
    "TextFilterTranslatedResult" "TextGenerator" "TextLabel" "TextService" "TextSource" "Texture"
    "TimerService" "Tool" "Torque" "TorsionSpringConstraint" "TotalCountTimeIntervalItem"
    "TouchInputService" "TouchTransmitter" "Trail" "Translator" "TremoloSoundEffect"
    "TriangleMeshPart" "TrussPart" "Tween" "TweenBase" "TweenInfo" "TweenService" "UDim" "UDim2"
    "UIAspectRatioConstraint" "UIBase" "UIBlur" "UIComponent" "UIConstraint" "UICorner"
    "UIDragDetector" "UIFlexItem" "UIGradient" "UIGridLayout" "UIGridStyleLayout" "UILayout"
    "UIListLayout" "UIPadding" "UIPageLayout" "UIScale" "UIShadow" "UISizeConstraint" "UIStroke"
    "UITableLayout" "UITextSizeConstraint" "UnionOperation" "UniqueIdLookupService"
    "UniversalConstraint" "UnreliableRemoteEvent" "User" "UserGameSettings" "UserInputService"
    "UserService" "UserSettings" "VRService" "ValueBase" "ValueCurve" "ValueCurveKey" "Vector2"
    "Vector2int16" "Vector3" "Vector3Curve" "Vector3Value" "Vector3int16" "VectorForce"
    "VehicleController" "VehicleSeat" "VelocityMotor" "VideoCapture" "VideoCaptureService"
    "VideoDisplay" "VideoFrame" "VideoPlayer" "VideoSampler" "VideoService" "ViewportCamera"
    "ViewportFrame" "VirtualInput" "VirtualInputManager" "VirtualUser" "VisibilityCheckDispatcher"
    "Visit" "VoiceChatService" "WebStreamClient" "WedgePart" "Weld" "WeldConstraint" "Wire"
    "WireframeHandleAdornment" "Workspace" "WorldModel" "WorldRoot" "WrapDeformer" "WrapLayer"
    "WrapTarget" "WrapTextureTransfer"))

([
  (field_expression
    table: (identifier) @namespace.builtin)
  (method_call_expression
    receiver: (identifier) @namespace.builtin)
]
  (#any-of? @namespace.builtin
    "Axes" "BrickColor" "CFrame" "CatalogSearchParams" "Color3" "ColorSequence"
    "ColorSequenceKeypoint" "DateTime" "DockWidgetPluginGuiInfo" "Enum" "Faces" "FloatCurveKey"
    "Font" "Instance" "InstanceHandle" "NumberRange" "NumberSequence" "NumberSequenceKeypoint"
    "OverlapParams" "Path2DControlPoint" "PathWaypoint" "PhysicalProperties" "Random" "Ray"
    "RaycastParams" "Rect" "Region3" "Region3int16" "RotationCurveKey" "SecurityCapabilities"
    "SharedTable" "TweenInfo" "UDim" "UDim2" "User" "ValueCurveKey" "Vector2" "Vector2int16"
    "Vector3" "Vector3int16")
  (#is-not? local))
