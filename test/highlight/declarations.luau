--!strict
-- <- keyword.directive

const answer: number = 42
-- <- keyword.storage.modifier
--    ^ constant
--            ^ type.builtin

const object = {}
--    ^^^^^^ constant

object.field = true
-- <- constant

object:update()
-- <- constant

object:update<<string>>()
-- <- constant

function object.reset(): ()
--       ^^^^^^ constant
--              ^^^^^ function.method
end

local copy = answer
--           ^^^^^^ constant

local with = copy
--    ^^^^ variable

local query = model:with()
--            ^^^^^ variable
--                  ^^^^ function.method

model.field = true
-- <- variable
--    ^^^^^ variable.other.member

declare extern type Widget with
-- <- keyword.storage.modifier
--      ^ keyword.storage.modifier
--             ^ keyword.storage.type
--                  ^ type
  read name: string
  -- <- keyword.storage.modifier
  --   ^ variable.other.member
  --         ^ type.builtin
end

@checked declare function create(value: number): Widget
-- ^ attribute
--       ^ keyword.storage.modifier
--               ^ keyword.function
--                        ^ function
--                               ^ variable.parameter

declare utf8: {
-- <- keyword.storage.modifier
--      ^^^^ variable.builtin
  codepoint: (string, number?, number?) -> (...number),
  -- <- variable.other.member
  codes: (string) -> ((string, number) -> (number, number), string, number),
  -- <- variable.other.member
}

function Widget.new(): Widget
--       ^^^^^^ variable
--              ^^^ function.method
--                     ^^^^^^ type
end

type Value = source.ValueHolder<data.Entry>
--           ^^^^^^ namespace
--                  ^^^^^^^^^^^ type
--                              ^^^^ namespace
--                                   ^^^^^ type

type Flags = {
  [string]: true,
  --        ^^^^ constant.builtin.boolean
}

type Nothing = nil
--             ^^^ constant.builtin

type Accessors = {
  read read: () -> (),
  -- <- keyword.storage.modifier
  --   ^^^^ variable.other.member
  write write: () -> (),
  -- <- keyword.storage.modifier
  --    ^^^^^ variable.other.member
}

local source = require("source")
--    ^^^^^^ variable

local data = require("data")
--    ^^^^ variable

model:transform<<Record>>()
-- <- variable
--    ^^^^^^^^^ function.method

local Players = game:GetService("Players")
--    ^^^^^^^ namespace
--              ^^^^ variable.builtin
--                   ^^^^^^^^^^ function.builtin

type function TypeFactory(value: number): number
-- <- keyword.storage.type
--      ^^^^^^^^ keyword.function
--               ^^^^^^^^^^^ type
end
-- <- keyword.function

const function operation(): ()
end

local callback = operation
--               ^ function

local function recover_call_highlight(value: boolean)
  value
  -- <- variable.parameter
  consume(value)
end

local function recover_field_call_highlight()
  local charm = {}
  charm.flags
  --    ^^^^^ variable.other.member
end

export type Example<Element> = (Element?) -> ()
--                  ^^^^^^^ type.parameter
--                              ^^^^^^^ type

type Packed<Value = string, Remaining... = ()> = () -> (Value, Remaining...)
--          ^^^^^ type.parameter
--                  ^^^^^^ type.builtin
--                          ^^^^^^^^^ type.parameter
--                                                      ^^^^^ type
--                                                             ^^^^^^^^^ type.parameter

local smaller = 1 < 2 and 3 > 2
--                ^ operator
--                          ^ operator

local function collect<Value, Remaining...>(value: Value, ...: Remaining...): Value
--                    ^ punctuation.bracket
--                                        ^ punctuation.bracket
--                     ^^^^^ type.parameter
--                            ^^^^^^^^^ type.parameter
--                                                 ^^^^^ type
--                                                             ^^^^^^^^^ type.parameter
--                                                                            ^^^^^ type
  return value
end

type Alias = number --- Documentation comment.
--   ^^^^^ type.definition
--                  ^ comment.documentation

local Account = {}

function Account.helpers.format()
--               ^^^^^^^ variable.other.member
--                       ^^^^^^ function
end

local format = function() end
--    ^^^^^^ function

type Pack<Values...> = (...number) -> Values...
--              ^^^ punctuation.special
--                      ^^^ punctuation.special

function Account:deposit(amount, ...)
--                               ^^^ variable.builtin
  for _ = 1, amount do
  --                ^^ keyword.control.repeat
    self.balance += select("#", ...)
    -- <- variable.builtin
  end
  -- <- keyword.control.repeat
  if amount then
    return
  end
  -- <- keyword.control.conditional
end
-- <- keyword.function
