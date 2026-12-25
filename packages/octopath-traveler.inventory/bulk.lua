local B={}
function B.build(v,ids,target)
 assert(target==1 or target==99,'Invalid target quantity')
 local rows,live,seen={},{},{}
 for i=0,v.slots-1 do
  local r=v.rows[i];rows[i]={id=r.id,quantity=r.quantity,next=r.next,bucket=r.bucket,used=r.used}
  if r.used then live[r.id]=i end
 end
 local slots,changed,added=v.slots,0,0
 for _,id in ipairs(ids) do
  assert(type(id)=='number' and id%1==0 and id>0 and not seen[id],'Invalid/duplicate category ID');seen[id]=true
  local i=live[id]
  if i~=nil then
   assert(rows[i].quantity<=99,'Existing quantity exceeds 99')
   if rows[i].quantity<target then rows[i].quantity=target;changed=changed+1 end
  else
   i=slots;slots=slots+1;live[id]=i
   rows[i]={id=id,quantity=target,used=true};added=added+1;changed=changed+1
  end
 end
 assert(slots<=8192,'Inventory exceeds supported size')
 local capacity=math.max(1024,math.ceil(slots/32)*32)
 local heads,bits={},{}
 for i=0,v.hashsize-1 do heads[i]=-1 end
 for i=0,capacity//32-1 do bits[i]=0 end
 local data={}
 for i=0,slots-1 do
  local r=rows[i]
  if r.used then
   local bucket=r.id & (v.hashsize-1)
   r.next=heads[bucket];r.bucket=bucket;heads[bucket]=i
   bits[i//32]=bits[i//32] | (1 << (i%32))
  end
  data[#data+1]=string.pack('<I4I4I4I4',r.id,r.quantity,(r.next or 0)&0xffffffff,(r.bucket or 0)&0xffffffff)
 end
 local bb,hh={},{}
 for i=0,capacity//32-1 do bb[#bb+1]=string.pack('<I4',bits[i]) end
 for i=0,v.hashsize-1 do hh[#hh+1]=string.pack('<I4',heads[i]&0xffffffff) end
 return {data=table.concat(data)..string.rep('\0',(capacity-slots)*16),bits=table.concat(bb),hash=table.concat(hh),slots=slots,capacity=capacity,added=added,changed=changed,rows=rows,live=live}
end
return B
