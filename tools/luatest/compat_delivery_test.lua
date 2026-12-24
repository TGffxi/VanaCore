-- Exercise the actual compatibility dispatcher with the release's LuaJIT.
-- Synthetic events; no game, network, or Trust code is required.
local f = assert(io.open(assert(arg[1]), 'rb'))
local source = f:read('*a')
f:close()
source = source:gsub('\r\n', '\n')
local first = assert(source:find('local CHANGING = {', 1, true))
local last = assert(source:find("-- 'keyboard' (dik", first, true))
local env = setmetatable({
    handlers = {},
    vana = { tasks = { spawn = function(fn, ...) return true, fn(...) end } },
    bit = require('bit'),
}, {__index = _G})
local load = assert(loadstring(source:sub(first, last - 1) .. '\nreturn CHANGING, raise_changing'))
setfenv(load, env)
local changing, raise = load()
local checks = 0
local function check(ok, label)
    assert(ok, label)
    checks = checks + 1
end
local function values(...) return {n = select('#', ...), ...} end
local function text_event(mode, injected, explicit, message)
    return {mode = mode, mode_modified = mode, injected = injected,
        windower_chat_input = explicit, message = message,
        message_modified = message, blocked = false}
end
-- All native modes and other queued routes retain their old arity.
-- Simulated menu action is intentionally a numeric-target command.
for mode = 0, 7 do
    for _, injected in ipairs({false, true}) do
        for _, name in ipairs({'/ja "Futae" 123', '/ws "Example" 456', '/echo test'}) do
            local e = text_event(mode, injected, false, name)
            local called = 0
            env.handlers['outgoing text'] = {
                {fn = function(...)
                    local v = values(...)
                    check(v.n == 3 and v[1] == name and v[2] == name and v[3] == false,
                        'native argument preservation')
                    called = called + 1
                    -- An observer that acts only on chat provenance must not swallow a native action.
                    if v[4] == 1 then return true end
                end},
                {fn = function(...) called = called + 1; check(select('#', ...) == 3, 'second native observer') end},
            }
            check(not raise('outgoing text', e) and not e.blocked and e.message_modified == name,
                'native action still delivered')
            check(called == 2, 'both subscribers called')
        end
    end
end
-- Missing provenance is not a positive tag.
local e = text_event(1, false, nil, '/echo ordinary')
check(values(changing['outgoing text'].args(e)).n == 3, 'absent provenance')
-- Explicit chat.input gets the documented additional parameter; event is
-- not swallowed by the dispatcher itself.
e = text_event(1, true, true, '/echo explicit')
env.handlers['outgoing text'] = {
    {fn = function(...)
        local v = values(...)
        check(v.n == 4 and v[4] == 1 and not v[3], 'explicit source')
        return 'changed'
    end},
    {fn = function(a,b,blocked,origin)
        check(a == '/echo explicit' and b == 'changed' and not blocked and origin == 1, 'modified text reaches next')
        return true
    end},
    {fn = function(a,b,blocked,origin)
        check(a == '/echo explicit' and b == 'changed' and blocked and origin == 1, 'blocked event still delivered')
    end},
}
check(raise('outgoing text', e) and e.blocked and e.message_modified == 'changed', 'explicit subscriber return preserved')
for _, name in ipairs({'incoming chunk','outgoing chunk'}) do
    local p = {id=0x28,data='original',data_modified='original',injected=false,blocked=false,vana_chunk=7}
    env.handlers[name] = {
        {fn=function(...)
            local v=values(...)
            check(v.n==5 and v[1]==0x28 and v[2]=='original' and v[3]=='original' and not v[4] and not v[5], 'packet arguments')
            return 'modified'
        end},
        {fn=function(id,original,modified,injected,blocked)
            check(original=='original' and modified=='modified' and not injected and not blocked, 'packet chaining')
            return true
        end},
        {fn=function(id,original,modified,injected,blocked)
            check(blocked and modified=='modified', 'packet reaches blocked observer')
        end},
    }
    check(raise(name,p) and p.data_modified=='modified', 'packet block semantics')
end
local incoming = {message='in',message_modified='in',mode=257,mode_modified=258,blocked=false}
env.handlers['incoming text'] = {{fn=function(...)
    local v=values(...)
    check(v.n==5 and v[1]=='in' and v[2]=='in' and v[3]==1 and v[4]==2 and v[5]==false, 'incoming text ABI')
end}}
check(not raise('incoming text',incoming), 'incoming text not blocked')
check(source:find('vana.chat.run(tostring(text), 1, true, true)',1,true) ~= nil, 'explicit input route still wired')
print(('compat delivery: %d checks passed'):format(checks))
