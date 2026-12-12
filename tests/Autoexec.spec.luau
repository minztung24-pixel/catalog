-- run is the bootstrap wrapped as function(game, readfile, getgenv, loadstring, warn).
return function(run)
    local function scenario(options)
        local calls, env, warnings = 0, {}, 0
        local player = {UserId=456,PlayerGui={FindFirstChild=function()return options.existing end}}
        local fake = {GameId=options.otherGame and 1 or 994732206,PlaceId=123}
        function fake:IsLoaded()return true end
        function fake:GetService(name)
            if name=="Players"then return {LocalPlayer=player}end
            assert(name=="HttpService");return game.HttpService
        end
        function fake:HttpGet(url)
            assert(url=="https://raw.githubusercontent.com/minztung24-pixel/catalog/main/load.lua")
            calls+=1;if options.failure then error("Fixture network failure")end
            return "fixture"
        end
        run(fake,function(path)
            assert(path=="BloxCatalog_Visualizer_994732206_456.json"or path=="BloxCatalog_Visualizer_123.json")
            local value
            if path=="BloxCatalog_Visualizer_994732206_456.json"then value=options.account else value=options.legacy end
            if value then return value end
            if options.settings then return options.settings end
            error("No saved settings")
        end,function()return env end,function(source)
            assert(source=="fixture");return function()env.executed=true end
        end,function()warnings+=1 end)
        return calls,env,warnings
    end
    for _,options in ipairs({{},{otherGame=true},{settings='{"autoExecute":false}'},{settings='{}'},
        {settings="bad json"},{existing=true,settings='{"autoExecute":true}'},
        {account='{"autoExecute":false}',legacy='{"autoExecute":true}'},
        {account='broken',legacy='{"autoExecute":true}'},{settings='{"autoExecute":"true"}'}})do
        local calls,env=scenario(options);assert(calls==0 and not env.executed,"Bootstrap must fail closed")
    end
    for _,options in ipairs({{settings='{"autoExecute":true}'},{legacy='{"autoExecute":true}'}})do
        local calls,env=scenario(options);assert(calls==1 and env.executed and not env.__BloxCatalogAutoStarting)
    end
    local failed,after,warnings=scenario({failure=true,settings='{"autoExecute":true}'})
    assert(failed==1 and not after.__BloxCatalogAutoStarting and not after.__BloxCatalogVisualizerAutoStarted and warnings==1)
    return "Game/settings/duplicate gates, execution and failed-load guard cleanup passed"
end
