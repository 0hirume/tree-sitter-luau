local Players = game:GetService("Players")
--[[            ^ variable.builtin ]]
--[[                 ^ function.builtin ]]
--[[                            ^ string.special ]]

Players:GetPlayers()
--[[    ^^^^^^^^^^ function.method.call ]]

consume(Players.PlayerAdded)
--[[            ^^^^^^^^^^^ variable.other.member ]]

print(math.abs(1), math.pi)
--[[ <- function.builtin ]]
--[[  ^ namespace.builtin ]]
--[[       ^ function.builtin ]]
--[[               ^ namespace.builtin ]]
--[[                    ^ constant.builtin ]]

local frozen = table.freeze({})
--[[           ^ namespace.builtin ]]
--[[                 ^ function.builtin ]]
--[[                        ^ constructor ]]

local format = print
local formatted = string.format("%s", format)
--[[              ^^^^^^ namespace.builtin ]]

module.start()
--[[ <- variable ]]
--[[   ^ function.call ]]

local handlers = {
  run = function() end,
  --[[ <- function.definition ]]
}

local part: Part? = Instance.new("Part")
--[[        ^^^^ type.builtin ]]
--[[                ^^^^^^^^ namespace.builtin ]]
--[[                         ^^^ function.call ]]

local size = UDim2.fromOffset(0, 0)
--[[         ^^^^^ namespace.builtin ]]
--[[               ^^^^^^^^^^ function.call ]]

local key = Enum.KeyCode.F4
--[[        ^^^^ namespace.builtin ]]

local finite = math.isfinite(1)
--[[           ^ namespace.builtin ]]
--[[                ^ function.builtin ]]

local wrapped = math
  .floor(1.5)
--[[^^^^ function.builtin ]]

local reflected = types.singleton("string")
--[[              ^ namespace.builtin ]]
--[[                    ^ function.builtin ]]

local reflectedAny = types.any
--[[                 ^ namespace.builtin ]]
--[[                       ^ constant.builtin ]]

local noContent = Content.none
--[[              ^ namespace.builtin ]]
--[[                      ^ constant.builtin ]]

local output = print
--[[           ^^^^^ function.builtin ]]

local print = output
--[[  ^^^^^ variable.definition ]]

local dataModel = game
--[[              ^^^^ variable.builtin ]]

local game = dataModel
--[[  ^^^^ variable.definition ]]

do
  local spawn = output
  consume(spawn)
  --[[    ^^^^^ variable.definition ]]
  spawn()
  --[[ <- variable.definition ]]
end

do
  const spawn = output
  consume(spawn)
  --[[    ^^^^^ constant.definition ]]
  spawn()
  --[[ <- constant.definition ]]
end

wait(1)
--[[ <- function.builtin ]]

local studio = settings()
--[[           ^^^^^^^^ function.builtin ]]

local value = shared.value
--[[          ^^^^^^ variable.builtin ]]

local category = debug.getmemorycategory()
--[[                   ^^^^^^^^^^^^^^^^^ function.builtin ]]

do
  local settings = {}
  consume(settings.theme)
  --[[    ^^^^^^^^ variable.definition ]]
end

do
  local UDim2 = {}
  UDim2.fromOffset(0, 0)
  --[[ <- variable.definition ]]
end
