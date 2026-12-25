-- Octopath Traveler, supplied CT build. No game allocator is called.
local M = {}
local function check(ok, text) if not ok then error(text, 0) end end
local function u(api, a)
 local v=api.readInteger(a);check(v~=nil,string.format('Cannot read %X',a));return v & 0xffffffff
end
local function s(api,a) local v=u(api,a);if v>=0x80000000 then return v-0x100000000 end return v end
local function q(api,a) local v=api.readQword(a);check(v~=nil,string.format('Cannot read pointer %X',a));return v end

function M.inspect(api, main)
 check(type(main)=='number' and main>=0x10000,'Game inventory is not initialized')
 local m=main+0x3a8
 local v={map=m,data=q(api,m),slots=u(api,m+8),capacity=u(api,m+12),bits=q(api,m+0x20),bitnum=u(api,m+0x28),bitmax=u(api,m+0x2c),first=s(api,m+0x30),free=u(api,m+0x34),hash=q(api,m+0x40),hashsize=u(api,m+0x48),rows={},live={},heads={}}
 if v.bits==0 then v.bits=m+0x10 end
 if v.hash==0 then v.hash=m+0x38 end
 check(v.data>=0x10000,'Invalid inventory data pointer')
 check(v.slots<=v.capacity and v.capacity<=10000,'Inventory capacity does not match this build')
 check(v.bitnum==v.slots and v.bitmax>=v.slots and v.bitmax<=65536 and v.bitmax%32==0,'Allocation bit layout does not match this build')
 check(v.free<=v.slots,'Invalid free-slot count')
 check(v.hashsize>0 and v.hashsize<=65536 and (v.hashsize & (v.hashsize-1))==0,'Invalid hash size')
 local function used(i) return ((u(api,v.bits+(i//32)*4) >> (i%32)) & 1)==1 end
 local livecount=0
 for i=0,v.slots-1 do
  local a=v.data+i*16
  v.rows[i]={id=u(api,a),quantity=u(api,a+4),next=s(api,a+8),bucket=u(api,a+12),used=used(i)}
  if v.rows[i].used then livecount=livecount+1 end
 end
 check(livecount==v.slots-v.free,'Live slots and allocation flags disagree')
 local seen,ids={},{}
 for b=0,v.hashsize-1 do
  local n=s(api,v.hash+b*4);v.heads[b]=n
  while n~=-1 do
   check(n>=0 and n<v.slots and not seen[n],'Invalid or cyclic inventory hash chain')
   local r=v.rows[n]
   check(r.used and r.bucket==b and (r.id & (v.hashsize-1))==b,'Item hash does not match the inventory index')
   check(not ids[r.id],'Duplicate item IDs in the inventory')
   seen[n]=true;ids[r.id]=true;v.live[r.id]=n;n=r.next
  end
 end
 for i=0,v.slots-1 do check(v.rows[i].used==(seen[i]==true),'An inventory entry is missing from the hash index') end
 local n,prev,freecount=v.first,-1,0
 while n~=-1 do
  check(n>=0 and n<v.slots and not v.rows[n].used,'Invalid free-slot chain')
  check(s(api,v.data+n*16)==prev,'Invalid free-slot previous link')
  prev=n;n=s(api,v.data+n*16+4);freecount=freecount+1
  check(freecount<=v.free,'Cyclic free-slot chain')
 end
 check(freecount==v.free,'Free-slot chain count does not match')
 v.available=v.free+math.max(0,math.min(v.capacity,v.bitmax)-v.slots)
 return v
end

function M.plan(api, main, id, amount, valid)
 check(type(id)=='number' and id==math.floor(id) and id>0 and id<0x7fffffff,'Choose a valid item ID')
 check(valid==nil or valid[id]==true,'This ID is not in the original normal-item/equipment list')
 check(type(amount)=='number' and amount==math.floor(amount) and amount>=1 and amount<=99,'Quantity must be an integer from 1 to 99')
 local v=M.inspect(api,main)
 local writes={}
 local function put(a,value) writes[#writes+1]={address=a,before=u(api,a),after=value & 0xffffffff} end
 if v.live[id]~=nil then
  local i=v.live[id];local old=v.rows[i].quantity
  check(old<=99 and old+amount<=99,'The resulting quantity would exceed 99; no change was made')
  put(v.data+i*16+4,old+amount)
  return {writes=writes,id=id,quantity=old+amount,added=amount,mode='stack',index=i,main=main}
 end
 check(v.available>0,'No reserved index space remains. This build does not expand the game allocator')
 local index=v.free>0 and v.first or v.slots
 local a=v.data+index*16
 local bucket=id & (v.hashsize-1)
 if v.free>0 then
  local nextfree=s(api,a+4)
  if nextfree~=-1 then put(v.data+nextfree*16,0xffffffff) end
  put(v.map+0x30,nextfree);put(v.map+0x34,v.free-1)
 end
 put(a,id);put(a+4,amount);put(a+8,v.heads[bucket]);put(a+12,bucket)
 local word=v.bits+(index//32)*4
 put(word,u(api,word) | (1 << (index%32)))
 if v.free==0 then put(v.map+8,v.slots+1);put(v.map+0x28,v.bitnum+1) end
 put(v.hash+bucket*4,index)
 return {writes=writes,id=id,quantity=amount,added=amount,mode='insert',index=index,main=main}
end

function M.apply(api, plan)
 for _,w in ipairs(plan.writes) do check(u(api,w.address)==w.before,'Inventory changed during preparation; retry after closing its menu') end
 local attempted={}
 local ok,err=pcall(function()
  for _,w in ipairs(plan.writes) do
   attempted[#attempted+1]=w
   check(api.writeInteger(w.address,w.after)==true,'Inventory write failed')
   check(u(api,w.address)==w.after,'Inventory write verification failed')
  end
  local after=M.inspect(api,plan.main)
  check(after.live[plan.id]==plan.index and after.rows[plan.index].quantity==plan.quantity,'Post-write inventory validation failed')
 end)
 if not ok then
  local restored=true
  for i=#attempted,1,-1 do
   local w=attempted[i]
   local rok,rval=pcall(api.writeInteger,w.address,w.before)
   local vok,vval=pcall(u,api,w.address)
   if not rok or rval~=true or not vok or vval~=w.before then restored=false end
  end
  error(tostring(err)..(restored and '\nOriginal bytes restored.' or '\nRollback incomplete: stop and reload your save.'),0)
 end
 return plan
end
return M
