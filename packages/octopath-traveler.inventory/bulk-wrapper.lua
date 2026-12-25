if syntaxcheck then return end
local base=getAddressSafe('Octopath_Traveler-Win64-Shipping.exe')
assert(base,'Attach CE to Octopath Traveler first')
local slot=base+0x289cc48
local owner=readQword(base+0x28db8d0)
assert(owner and owner>0x10000,'Game allocator unavailable')
local vt=readQword(owner)
local malloc=readQword(vt+16)
local free=readQword(vt+32)
assert(malloc==base+0x243be0 and free==base+0x23b290,'Unsupported game allocator/build')
local api={readInteger=readInteger,readQword=readQword,writeInteger=writeInteger}
local function get(a,n)
 local b=readBytes(a,n,true);assert(b and #b==n,'Memory read failed');return b
end
local function same(a,b)
 if #a~=#b then return false end
 for i=1,#a do if a[i]~=b[i] then return false end end
 return true
end
local function put(a,b)
 assert(writeBytes(a,b)~=false,'Memory write failed')
 assert(same(get(a,#b),b),'Memory verification failed')
end
local function bytes(s) return {string.byte(s,1,#s)} end
local blocks={}
local function alloc(n)
 local p=executeCodeEx(0,nil,malloc,owner,n,16)
 assert(p and p>0x10000,'Game allocation failed')
 blocks[#blocks+1]=p;return p
end
local paused,published=false,false
local oldheader,map,previous,main
local ok,result=pcall(function()
 main=readQword(slot);local v=Inventory.inspect(api,main)
 local initial=Bulk.build(v,CATEGORY,TARGET)
 if initial.changed==0 then return initial end
 -- Allocate while the game runs: no allocator call may occur under pause().
 local d=alloc(initial.capacity*16)
 local b=alloc(initial.capacity//8)
 local hashsize=v.hashsize
 local h=alloc(hashsize*4)
 pause();paused=true
 assert(readQword(slot)==main,'Game state changed; retry')
 v=Inventory.inspect(api,main)
 local p=Bulk.build(v,CATEGORY,TARGET)
 assert(p.capacity==initial.capacity and v.hashsize==hashsize,'Inventory changed during allocation; retry')
 put(d,bytes(p.data));put(b,bytes(p.bits));put(h,bytes(p.hash))
 map=v.map;oldheader=get(map,0x4c);previous=v
 local packed={}
 for i=1,#oldheader do packed[i]=oldheader[i] end
 local function header(offset,fmt,value)
  local s=bytes(string.pack(fmt,value));for j=1,#s do packed[offset+j]=s[j] end
 end
 header(0,'<I8',d);header(8,'<I4',p.slots);header(12,'<I4',p.capacity)
 header(0x20,'<I8',b);header(0x28,'<I4',p.slots);header(0x2c,'<I4',p.capacity)
 header(0x40,'<I8',h)
 -- All new buffers are complete before publishing any new pointer.
 published=true;put(map,packed)
 local after=Inventory.inspect(api,main)
 assert(after.slots==p.slots and after.free==v.free,'Post-write size mismatch')
 for _,id in ipairs(CATEGORY) do
  local i=after.live[id];assert(i~=nil and after.rows[i].quantity>=TARGET,'Post-write item mismatch')
 end
 for id,i in pairs(v.live) do
  assert(after.live[id]==i and after.rows[i].quantity>=v.rows[i].quantity,'Existing inventory changed')
 end
 return p
end)
local restored=true
if not ok and published then
 restored=pcall(function() put(map,oldheader);Inventory.inspect(api,main) end)
end
if paused then
 local resumed=pcall(unpause)
 if not resumed then error('Resume the game manually in CE before continuing') end
end
if ok and published then
 -- The new buffers are now game-owned; only release the replaced heap buffers.
 blocks={previous.data}
 if previous.bits~=previous.map+0x10 then blocks[#blocks+1]=previous.bits end
 if previous.hash~=previous.map+0x38 then blocks[#blocks+1]=previous.hash end
end
if restored then
 for _,p in ipairs(blocks) do pcall(executeCodeEx,0,nil,free,owner,p) end
end
if not ok then error(tostring(result)..(restored and '\nInventory restored.' or '\nRollback failed: reload your save.')) end
showMessage(string.format('%s: %d types checked, %d newly added, %d updated.\nClose and reopen the inventory. Repeating this action does not duplicate items.',CATEGORY_NAME,#CATEGORY,result.added,result.changed))
