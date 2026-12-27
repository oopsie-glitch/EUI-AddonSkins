-- Registration is independent from LFG Forever, Retail and missing dependencies.
do
local saved={LFGEnhanced=_G.LFGEnhanced,WOW_PROJECT_ID=_G.WOW_PROJECT_ID,WOW_PROJECT_CAMELOT=_G.WOW_PROJECT_CAMELOT}
local module,definition
local ns={RegisterSkinDefinition=function(id,fn)assert(id=="LFGHowItShouldBe");definition=fn end,
 RegisterModule=function(id,label,available,install)module={id=id,label=label,available=available,install=install}end}
assert(loadfile("EUIAddonSkins/Skins/LFGHowItShouldBe.lua"))("EUIAddonSkins",ns)
assert(definition and not module,"deferred factory")
definition()
WOW_PROJECT_CAMELOT=14;WOW_PROJECT_ID=14;LFGEnhanced=nil
assert(not module.available(),"missing target")
LFGEnhanced={GetTutorialContext=function()return{}end,Options={Show=function()end},version="future-compatible"}
assert(module.available(),"capability contract, no version allowlist")
WOW_PROJECT_ID=1;assert(not module.available(),"not Retail")
WOW_PROJECT_ID=14;LFGEnhanced.Options.Show=nil;assert(not module.available(),"incompatible optional surface")
LFGEnhanced=saved.LFGEnhanced
WOW_PROJECT_ID=saved.WOW_PROJECT_ID;WOW_PROJECT_CAMELOT=saved.WOW_PROJECT_CAMELOT
print("LFG How It Should Be independent registration contracts passed")
end
