-- Client/catalog gating is tested without requiring external source downloads.
local definition, module
local ns = {
 RegisterSkinDefinition=function(id,fn)assert(id=="WowSimsExporter");definition=fn end,
 RegisterModule=function(id,label,available,install)
  assert(id=="WowSimsExporter" and label=="WoWSims Exporter")
  module={available=available,install=install}
 end,
}
local target
LibStub=function(name,silent)
 assert(name=="AceAddon-3.0" and silent==true)
 return {GetAddon=function(_,id,quiet)assert(id=="WowSimsExporter" and quiet);return target end}
end
assert(loadfile("EUIAddonSkins/Skins/WowSimsExporter.lua"))("EUIAddonSkins",ns)
assert(definition and not module,"adapter bypassed deferred activation")
definition()
WOW_PROJECT_CAMELOT=18;WOW_PROJECT_ID=1
target={CreateWindow=function()end}
assert(not module.available(),"unsupported modern Retail activated")
WOW_PROJECT_ID=18
assert(module.available(),"Forever capability gate rejected compatible target")
target=nil;assert(not module.available())
target={};assert(not module.available(),"missing completed-window API accepted")
target={CreateWindow=function()end,version="future-compatible"}
assert(module.available(),"release metadata became a runtime restriction")
WOW_PROJECT_CAMELOT=nil;WOW_PROJECT_ID=nil;LibStub=nil
print("PASS WoWSims Exporter deferred registration, Forever capability, missing target and future metadata gates")
