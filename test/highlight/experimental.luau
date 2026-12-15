export const LIMIT = 64
--[[ <- keyword.storage.modifier ]]
--[[   ^ keyword.storage.modifier ]]
--[[                 ^ constant.numeric.integer ]]

export class Child extends package.Base
--[[ <- keyword.storage.modifier ]]
--[[   ^ keyword.storage.modifier ]]
--[[         ^ type.class.public.definition ]]
--[[                       ^ namespace ]]
--[[                               ^ type ]]
  public value: number
  --[[ <- keyword.storage.modifier ]]
  --[[   ^ variable.other.member.public.definition ]]
  --[[          ^ type.builtin ]]

  function get(self): number
  --[[ <- keyword.function ]]
  --[[     ^ function.method.definition ]]
  --[[         ^ variable.parameter.definition ]]
    return self.value
  end
end

class Account
--[[  ^^^^^^^ type.class.definition ]]
  private balance: number
  --[[    ^^^^^^^ variable.other.member.private.definition ]]

  public function deposit(self): ()
  --[[            ^^^^^^^ function.method.public.definition ]]
  end
end

export function build(): () end
--[[            ^^^^^ function.public.definition ]]

open class Parent
--[[ <- keyword.storage.modifier ]]
--[[ ^ keyword.storage.modifier ]]
end

const current = source
--[[  ^^^^^^^ constant.definition ]]

if local current = source then
--[[^^^^ keyword.storage.modifier ]]
--[[     ^^^^^^^ variable.definition ]]
  consume(current)
  --[[    ^^^^^^^ variable.definition ]]
elseif const alternate = source then
--[[   ^^^^^ keyword.storage.modifier ]]
--[[         ^^^^^^^^^ constant.definition ]]
  consume(alternate)
  --[[    ^^^^^^^^^ constant.definition ]]
else
  consume(current)
  --[[    ^^^^^^^ constant.definition ]]
end

consume(current)
--[[    ^^^^^^^ constant.definition ]]

local selected = current
local result = if local current = current
--[[              ^^^^^ keyword.storage.modifier ]]
--[[                    ^^^^^^^ variable.definition ]]
--[[                              ^^^^^^^ constant.definition ]]
then current
--[[ ^^^^^^^ variable.definition ]]
elseif const selected = selected
--[[   ^^^^^ keyword.storage.modifier ]]
--[[         ^^^^^^^^ constant.definition ]]
--[[                    ^^^^^^^^ variable.definition ]]
then selected
--[[ ^^^^^^^^ constant.definition ]]
else current
--[[ ^^^^^^^ constant.definition ]]

consume(current, selected)
--[[    ^^^^^^^ constant.definition ]]
--[[             ^^^^^^^^ variable.definition ]]

while const selected = selected do
--[[  ^^^^^ keyword.storage.modifier ]]
--[[        ^^^^^^^^ constant.definition ]]
--[[                   ^^^^^^^^ variable.definition ]]
  consume(selected)
  --[[    ^^^^^^^^ constant.definition ]]
end

consume(selected)
--[[    ^^^^^^^^ variable.definition ]]
