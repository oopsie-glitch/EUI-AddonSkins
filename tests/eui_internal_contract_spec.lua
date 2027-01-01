local Factory=assert(loadfile(assert(os.getenv('EUI_CONTRACT_INTERNAL'))))()
local E,EnsureDB=Factory()
local oldDB,oldEDM,oldSV=EllesmereUIDB,_EDM_DB,EllesmereUIDamageMetersDB
EllesmereUIDB=nil;_EDM_DB=nil;EllesmereUIDamageMetersDB=nil
assert(EnsureDB()==nil,'absent damage-meter library should remain optional')
local created=0
E.Lite={NewDB=function(name)assert(name=='EllesmereUIDamageMetersDB');created=created+1;return {profile={dm={}}}end}
local db=EnsureDB();assert(db==_EDM_DB and EnsureDB()==db and created==1,'profile export/init is no longer idempotent')
local t,n,o=E.BuildBarTextureTables(true)
assert(#o==22 and n.none and not t.none and t.matte)
local u=E.BuildBarTextureTables(true);assert(t~=u,'fresh catalog ownership contract changed')
t.localOnly='owned';assert(not u.localOnly,'independent consumers shared mutation')
assert(E.ResolveTexturePath(t,'matte','fallback')==t.matte)
assert(E.ResolveTexturePath(nil,true,'fallback')=='fallback')
assert(E.ResolveTexturePath(nil,nil,'fallback')=='fallback')
E.BlizzWindowSkinsKilled=function()return true end
E.GetThirdPartySkinStyle=function()return 'eui'end
assert(E.GetBlizzWindowStyle('tp:Owned')=='eui','third-party style inherited native kill switch')
assert(E.GetBlizzWindowStyle('test')=='off')
E.BlizzWindowSkinsKilled=function()return false end
EllesmereUIDB={testOn=false};assert(E.GetBlizzWindowStyle('test')=='off')
assert(E.ProfileWindowSkinLook(nil)==nil)
E.IS_FOREVER=true;assert(E.ProfileWindowSkinLook({windowSkinLook='forever'})=='forever')
E.IS_FOREVER=false;assert(E.ProfileWindowSkinLook({windowSkinLook='forever'})=='blizzard')
assert(E.ProfileWindowSkinLook({fonts={_styleSlots={active='classic'}}})=='classic')
EllesmereUIDB.windowSkinStyleSlots={};assert(E.ProfileWindowSkinLook({})=='eui')
EllesmereUIDB,_EDM_DB,EllesmereUIDamageMetersDB=oldDB,oldEDM,oldSV
EUI_INTERNAL_CONTRACT_RESULT='optional profile export; fresh texture catalogs; legacy texture keys; native/third-party gates; Retail/Forever profile semantics'
print('PASS pinned internal dependency behavior contracts (no runtime adoption)')
