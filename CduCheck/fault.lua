return function(n,row)
  if n.condition=="Broken" then return "Broken" end
  if n.working==false and n.condition~="Starting" then return "Not working" end
  if n.requiresDrain and #n.drain==0 then return "Drain required" end
  if row.shortage and row.shortage>0.001 then return ("Short %.1f kW"):format(row.shortage) end
end
