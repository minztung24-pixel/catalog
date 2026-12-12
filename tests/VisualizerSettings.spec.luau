return function(Settings)
    local http=game:GetService("HttpService")
    local files={}
    local api={http=http,placeId=1,readfile=function(path)assert(files[path]);return files[path]end,
        writefile=function(path,text)files[path]=text end}
    local data,save,_,path=Settings.new(api)
    assert(not data.autoExecute,"Auto Execute must require an explicit saved opt-in")
    data.avatar="SampleUser";data.race="Shark";data.dracoColor="Green";data.controls={T=true};data.stateSlots={["6"]=true};data.autoExecute=false
    assert(save())
    local loaded=Settings.new(api)
    assert(loaded.avatar==data.avatar and loaded.race=="Shark"and loaded.controls.T and loaded.stateSlots["6"]and not loaded.autoExecute)
    local on=Settings.decode('{"version":1,"autoExecute":true}',http);assert(on.autoExecute)
    local imported=Settings.decode("CATALOG1:"..files[path],http)
    assert(imported.race=="Shark"and imported.dracoColor=="Green"and imported.avatar=="SampleUser")
    assert(save());files[path]="truncated"
    assert(Settings.new(api).race=="Shark","A damaged primary file falls back to the validated backup")
    assert(not pcall(Settings.decode,'{"version":2}',http))
    assert(not pcall(Settings.decode,string.rep("x",65537),http))
    local safe=Settings.decode('{"version":1,"avatar":"../unsafe","race":"invalid","controls":{"bad":true}}',http)
    assert(safe.avatar==""and safe.race==""and not next(safe.controls))
    api.writefile=function()error("disk full")end
    assert(not save()and files[path],"A failed save reports failure without destroying the existing file")
    return true
end
