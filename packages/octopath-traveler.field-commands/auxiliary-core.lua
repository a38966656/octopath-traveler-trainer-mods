local M={}
local function int(v,lo,hi) return type(v)=='number' and v%1==0 and v>=lo and v<=hi end
local function ptr(v) return int(v,0x10000,0x7fffffffffff) end
local function q(api,a) local v=api.readQword(a); assert(ptr(v),'Pointer unavailable; load a save / enter the battle first.');return v end
function M.resolve(api)
 local base=api.base();assert(ptr(base),'Attach to the game first.')
 local main=q(api,base+0x289cc48);local stat=q(api,main+0x370)
 local address=stat+0x158;local balance=api.readInteger(address)
 assert(int(balance,0,99999999),'Unsupported money value.')
 return {base=base,main=main,stat=stat,address=address,balance=balance,pid=api.pid()}
end
function M.armRefund(api,now)
 local s=M.resolve(api);s.started=now;s.status='waiting';return s
end
function M.pollRefund(api,s,now)
 if s.status~='waiting' then return s.status end
 if now<s.started or now-s.started>=120000 then s.status='timeout';return s.status end
 local current=M.resolve(api)
 if current.pid~=s.pid or current.base~=s.base or current.main~=s.main or current.stat~=s.stat then s.status='changed';return s.status end
 if current.balance>=s.balance then s.balance=current.balance;return 'waiting' end
 -- Recheck just before the single write. A concurrently changed balance cancels.
 if api.readInteger(s.address)~=current.balance then s.status='changed';return s.status end
 local amount=s.balance-current.balance
 if api.writeInteger(s.address,s.balance)~=true or api.readInteger(s.address)~=s.balance then s.status='error';return s.status end
 s.refunded=amount;s.status='done';return s.status
end
function M.planDuel(api)
 local base=api.base();assert(ptr(base),'Attach to the game first.')
 local battle=q(api,base+0x289cbc8)
 local list=q(api,battle+0x4c0)
 local count=api.readInteger(battle+0x4c8);local capacity=api.readInteger(battle+0x4cc)
 assert(count==2 and int(capacity,2,16),'Only the verified one-opponent duel layout is supported.')
 local first=q(api,list);local enemy=q(api,list+8)
 assert(enemy~=first,'Invalid duel roster.')
 assert(api.readQword(enemy)==base+0x1b58988,'Unsupported enemy data class.')
 local owner=q(api,enemy+0x160);assert(q(api,owner+0x20)==enemy,'Enemy owner check failed.')
 local component=q(api,enemy+0x3d8);assert(q(api,component+0xe0)==enemy,'Enemy component check failed.')
 local id=api.readInteger(enemy+0x3e0);local hp=api.readInteger(enemy+0x3e4);local maxhp=api.readInteger(enemy+0x3ec)
 local sp=api.readInteger(enemy+0x3e8);local maxsp=api.readInteger(enemy+0x3f0)
 assert(int(id,9,1000000) and int(maxhp,1,99999999) and int(hp,1,maxhp),'No living validated opponent found.')
 assert(int(maxsp,0,99999999) and int(sp,0,maxsp),'Enemy stat layout does not match.')
 return {base=base,battle=battle,list=list,enemy=enemy,id=id,hp=hp,maxhp=maxhp,pid=api.pid(),address=enemy+0x3e4}
end
function M.applyDuel(api,plan)
 local fresh=M.planDuel(api)
 for _,k in ipairs({'pid','base','battle','list','enemy','id','hp','maxhp'}) do assert(fresh[k]==plan[k],'Battle changed before applying; retry during your turn.') end
 if plan.hp==1 then return 'already' end
 assert(api.writeInteger(plan.address,1)==true,'Could not write enemy HP.')
 assert(api.readInteger(plan.address)==1,'Enemy HP verification failed.')
 return 'done'
end
return M
