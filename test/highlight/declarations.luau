--!strict
--[[ <- keyword.directive ]]

const answer: number = 42
--[[ <- keyword.storage.modifier ]]
--[[  ^ constant.definition ]]
--[[          ^ type.builtin ]]

const object = {}
--[[  ^^^^^^ constant.definition ]]

object.field = true
--[[ <- constant.definition ]]

object:update()
--[[ <- constant.definition ]]

object:update<<string>>()
--[[ <- constant.definition ]]

function object.reset(): ()
--[[     ^^^^^^ constant.definition ]]
--[[            ^^^^^ function.definition ]]
end

local copy = answer
--[[         ^^^^^^ constant.definition ]]

local with = copy
--[[  ^^^^ variable.definition ]]

local query = model:with()
--[[          ^^^^^ variable ]]
--[[                ^^^^ function.method.call ]]

model.field = true
--[[ <- variable ]]
--[[  ^^^^^ variable.other.member.modification ]]

declare extern type Widget with
--[[ <- keyword.storage.modifier ]]
--[[    ^ keyword.storage.modifier ]]
--[[           ^ keyword.storage.type ]]
--[[                ^ type.declaration ]]
  read name: string
  --[[ <- keyword.storage.modifier ]]
  --[[ ^ variable.other.member.readonly.declaration ]]
  --[[       ^ type.builtin ]]
end

@checked declare function create(value: number): Widget
--[[^ attribute ]]
--[[     ^ keyword.storage.modifier ]]
--[[             ^ keyword.function ]]
--[[                      ^ function.declaration ]]
--[[                             ^ variable.parameter.declaration ]]

declare utf8: {
--[[ <- keyword.storage.modifier ]]
--[[    ^^^^ namespace.builtin ]]
  codepoint: (string, number?, number?) -> (...number),
  --[[ <- variable.other.member.declaration ]]
  codes: (string) -> ((string, number) -> (number, number), string, number),
  --[[ <- variable.other.member.declaration ]]
}

function Widget.new(): Widget
--[[     ^^^^^^ variable ]]
--[[            ^^^ function.definition ]]
--[[                   ^^^^^^ type ]]
end

type Value = source.ValueHolder<data.Entry>
--[[         ^^^^^^ namespace ]]
--[[                ^^^^^^^^^^^ type ]]
--[[                            ^^^^ namespace ]]
--[[                                 ^^^^^ type ]]

type Flags = {
  [string]: true,
  --[[      ^^^^ constant.builtin.boolean ]]
}

type Nothing = nil
--[[           ^^^ constant.builtin ]]

type Accessors = {
  read read: () -> (),
  --[[ <- keyword.storage.modifier ]]
  --[[ ^^^^ variable.other.member.readonly.declaration ]]
  write write: () -> (),
  --[[ <- keyword.storage.modifier ]]
  --[[  ^^^^^ variable.other.member.declaration ]]
}

local source = require("source")
--[[  ^^^^^^ variable.definition ]]

local data = require("data")
--[[  ^^^^ variable.definition ]]

model:transform<<Record>>()
--[[ <- variable ]]
--[[  ^^^^^^^^^ function.method.call ]]

local Players = game:GetService("Players")
--[[  ^^^^^^^ namespace.definition ]]
--[[            ^^^^ variable.builtin ]]
--[[                 ^^^^^^^^^^ function.builtin ]]

type function TypeFactory(value: number): number
--[[ <- keyword.storage.type ]]
--[[    ^^^^^^^^ keyword.function ]]
--[[             ^^^^^^^^^^^ type.definition ]]
end
--[[ <- keyword.function ]]

const function operation(): ()
end

local callback = operation
--[[             ^ function.definition ]]

local function recover_call_highlight(value: boolean)
  value
  --[[ <- variable.parameter.definition ]]
  consume(value)
end

local function recover_field_call_highlight()
  local charm = {}
  charm.flags
  --[[  ^^^^^ variable.other.member ]]
end

export type Example<Element> = (Element?) -> ()
--[[                ^^^^^^^ type.parameter.definition ]]
--[[                            ^^^^^^^ type ]]

type Packed<Value = string, Remaining... = ()> = () -> (Value, Remaining...)
--[[        ^^^^^ type.parameter.definition ]]
--[[                ^^^^^^ type.builtin ]]
--[[                        ^^^^^^^^^ type.parameter.definition ]]
--[[                                                    ^^^^^ type ]]
--[[                                                           ^^^^^^^^^ type.parameter ]]

local smaller = 1 < 2 and 3 > 2
--[[              ^ operator ]]
--[[                        ^ operator ]]

local function collect<Value, Remaining...>(value: Value, ...: Remaining...): Value
--[[                  ^ punctuation.bracket ]]
--[[                                      ^ punctuation.bracket ]]
--[[                   ^^^^^ type.parameter ]]
--[[                          ^^^^^^^^^ type.parameter ]]
--[[                                               ^^^^^ type ]]
--[[                                                           ^^^^^^^^^ type.parameter ]]
--[[                                                                          ^^^^^ type ]]
  return value
end

type Alias = number --- Documentation comment.
--[[ ^^^^^ type.alias.definition ]]
--[[                ^ comment.line.documentation ]]

local _unused = 1.5
--[[  ^^^^^^^ comment.unused ]]

local ratio = 1.5
--[[          ^^^ constant.numeric.float ]]

local count = 0x10
--[[          ^^^^ constant.numeric.integer ]]

total += ratio
--[[ <- variable.modification ]]

local function ignore(_value) end
--[[                  ^^^^^^ comment.unused ]]

export type Shape = number
--[[        ^^^^^ type.alias.public.definition ]]

type Frozen = {
  read size: number,
  --[[ ^^^^ variable.other.member.readonly.declaration ]]
}

declare function spawn(callback: () -> ()): ()
--[[             ^^^^^ function.declaration ]]

@deprecated
function legacy() end
--[[     ^^^^^^ function.deprecated.definition ]]

@[deprecated]
local function obsolete() end
--[[           ^^^^^^^^ function.deprecated.definition ]]

local Account = {}

function Account.helpers.format()
--[[             ^^^^^^^ variable.other.member ]]
--[[                     ^^^^^^ function.definition ]]
end

local format = function() end
--[[  ^^^^^^ function.definition ]]

type Pack<Values...> = (...number) -> Values...
--[[            ^^^ punctuation.special ]]
--[[                    ^^^ punctuation.special ]]

function Account:deposit(amount, ...)
--[[                             ^^^ variable.builtin ]]
  for _ = 1, amount do
  --[[              ^^ keyword.control.repeat ]]
    self.balance += select("#", ...)
    --[[ <- variable.builtin ]]
  end
  --[[ <- keyword.control.repeat ]]
  if amount then
    return
  end
  --[[ <- keyword.control.conditional ]]
end
--[[ <- keyword.function ]]

declare extern type Frame with
  function resize(self, size: number): ()
  --[[                  ^^^^ variable.parameter.declaration ]]
end

declare function configure(workspace: number, class: class): ()
--[[                       ^^^^^^^^^ variable.parameter.declaration ]]
--[[                                                 ^^^^^ type.builtin ]]

local root = workspace
--[[         ^^^^^^^^^ variable.builtin ]]

local matches = class.isa(root, Frame)
--[[            ^^^^^ namespace.builtin ]]
--[[                  ^^^ function.builtin ]]
