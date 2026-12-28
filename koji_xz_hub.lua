local success, err = pcall(function()
    -- KOJI XZ HUB | U11 Part 1 | LocalScript
    -- Catalog source: the supplied lists. Preview selection never changes live game state.
    local function log(message)
        warn("[KOJI XZ HUB] Error: " .. tostring(message))
    end
    local function service(name)
        local ok, result = pcall(function() return game:GetService(name) end)
        if ok then return result end
        log(result)
        return nil
    end
    local players = service("Players")
    local input = service("UserInputService")
    local run = service("RunService")
    if not (players and input and run) then return end

    local function read(obj, key, fallback)
        if obj and key then
            local ok, value = pcall(function() return obj[key] end)
            if ok and value ~= nil then return value end
        end
        return fallback
    end
    local function write(obj, key, value)
        if not obj or not key or value == nil then return end
        local ok, message = pcall(function()
            if obj[key] ~= value then obj[key] = value end
        end)
        if not ok then log(message) end
    end
    local LP, PG
    local deadline = os.clock() + 15
    repeat
        LP = read(players, "LocalPlayer")
        if LP then
            local ok, result = pcall(function() return LP:WaitForChild("PlayerGui", 5) end)
            if ok then PG = result end
        end
        if not PG then task.wait(0.1) end
    until PG or os.clock() >= deadline
    if not (LP and PG and read(PG, "Parent")) then return end

    -- Finite array work only. Heartbeat is the single periodic callback.
    local function each(list, fn)
        if type(list) ~= "table" then return end
        for i = 1, #list do
            if i % 64 == 0 then task.wait(0.05) end
            local item = list[i]
            if item ~= nil then fn(item, i) end
        end
    end
    local function words(text) return string.split(text, "|") end
    local catalog = {
        {
            bosses = words("Smoky|Tashi|Buggy the Clown|The Captain|The Barbaric|Shark Man|Dark Leg|Dory|King Snow|Little Dear|Candle Man|Bomb Man|King of Sand|Ball Man|Rumble Man|Leader|Pasta|Wolf|Giraffe|Leo|Shadow Master|Expert Swordman"),
            islands = words("Starter Island|Pirate Island|Soldier Island|Shark Island|Chef Ship|Snow Island|Sand Kingdom|Sky Island|Bubble Island|Lobby Island|Zombie Island|Stone Arena"),
            items = words("Leather|Iron|Wood"),
            quests = words("Basic Training [Lv. 100]|Pirate Hunt [Lv. 300]")
        },
        {
            bosses = words("Sea King|Hydra|King Samurai|Dragon|Jack o'Lantern|Ms. Mother|Kraken Tentacle|Ghost Ship|Duke|Magician|Kitsune Samurai|Gazelle Man|Violet Samurai|Bear Man|Bean|Meji|Petra|Kappa|Joey|Sunken Vessel|Biscuit Man|Dough Master|Ice King|Crimson Demon|Sally|Dark Beard|Pondere|Hefty|Lucidus"),
            islands = words("Kingdom Island|Snow Island|Desert Island|Skull Island|Floresco Town|Floresco Town 2|Halloween Island|Loaf Island"),
            items = words("Coral|Pearl|Shark's Canine|Sea King's Fin|Hydra's Tail"),
            quests = words("Sea Beast Slayer [Lv. 1500]|Hydra Hunt [Lv. 2200]")
        },
        {
            bosses = words("Depth King|Serpent|Pteranodon|Lord of Saber|Bushido Ape|Abyssal Tyrant|Chaos Kraken|Deepsea Crusher|Drakenfyr the Inferno King|Galleon|Ghost Galleon|Kraken Galleon|Royal Galleon|Whale Galleon"),
            islands = words("Floating Island|Volcano Island|Ice Castle|The Unearthly|The Shallow|Primeval Isle|Drakenhold Fortress|Land of Detention|Forgotten Coliseum|Crownfall Isle|Halloween Island"),
            items = words("Essence of Fire|Log|Coral|Pearl|Leather|Shark's Canine|Rusted Trident|Samurai's Badage|Candy|Depth Scale|Depth Crystal|Depth King's Blood|Turtle Core|Ancient Shell|Depth King's Armor|Chronicle's Lore|Samurai Bandage|Iron Ingot|Pile of Bones|Withered Straw|Corrupted String|Rotten Handle"),
            quests = words("Deep Diver [Lv. 4000]|Serpent Slayer [Lv. 3500]"),
            styles = words("Dark Leg V3|Cyborg V3|Dragon Claw V3|Electro V2"),
            races = words("Human|Animal|Fish|Angel|Demon|Sea Beast"),
            fruits = words("Erebus|Dragon|Demon|Dough")
        }
    }
    local drops = words("Depth Scale|Depth Crystal|Depth King's Blood|Turtle Core|Depth King's Tail|Ancient Shell|Depth King's Armor|Chronicle's Lore")
    local duration = {
        ["Depth King"] = 10800, Serpent = 5400, Pteranodon = 7200,
        ["Lord of Saber"] = 3600, ["Abyssal Tyrant"] = 7200,
        ["Chaos Kraken"] = 7200, ["Deepsea Crusher"] = 7200,
        ["Drakenfyr the Inferno King"] = 7200, Galleon = 1800
    }
    local details = {
        ["Depth King"] = "NEW / 3h", Serpent = "1h30m",
        Pteranodon = "Lv. 12500 / 2h", ["Lord of Saber"] = "Lv. 8500 / 1h",
        ["Bushido Ape"] = "Lv. 5000 / Blood Moon", ["Abyssal Tyrant"] = "2h",
        ["Chaos Kraken"] = "2h", ["Deepsea Crusher"] = "2h",
        ["Drakenfyr the Inferno King"] = "2h", Galleon = "30m / 3M HP"
    }
    local names = words("HUD Information|Main Farm|Halloween|Material|Boss|Boss Live|Sea|Dungeon|Upgrades & Unlocks|Shop / Fruit|Players & ESP|Server & Travel|Webhook|Settings|GUI HUD")
    local C = {}
    local palette = words("0C0B0A|100F0E|191817|262421|302D2A|393632|FFAA32|503A1C|F5F5F5|B8B8B8")
    each(palette, function(hex, i) C[i] = Color3.fromHex(hex) end)
    local black, side, panel, row, field, border, amber, active, white, muted = table.unpack(C)
    local state, queues, picked = {}, {{}, {}, {}}, {{}, {}, {}}
    each(names, function(_, i) state[i] = {} end)
    local function getState(tab, key)
        local group = tab and state[tab]
        return group ~= nil and key ~= nil and group[key] == true
    end
    local function setState(tab, key, val)
        local group = tab and state[tab]
        if group and type(key) == "string" then group[key] = val == true end
    end
    setState(14, "manager", true)
    setState(15, "clock", true)
    local tab, sea, percent = 1, 3, 100
    local opened, notice, timer, dragging, slider
    local collapsed, compact, navOpen, closed = false, false, false, false
    local started = os.clock()
    local universe = read(game, "GameId", 0)
    local place = read(game, "PlaceId", 0)
    local target = universe == 1451439645
    local location = target and (place == 4520749081 and "Start place" or "Target universe") or "Local preview"
    local stamp = "KojiXZ_Local_11P1"
    local permanent, transient = {}, {}
    local gui
    local function alive()
        return not closed and gui ~= nil and read(gui, "Parent") == PG
    end
    local unload
    local function safe(fn)
        return function(...)
            if not alive() then
                if unload and not closed then pcall(unload, true) end
                return
            end
            local ok, result = pcall(fn, ...)
            if not ok then log(result) end
        end
    end
    local function bind(store, object, signal, fn)
        local event = read(object, signal)
        if not event or not store or type(fn) ~= "function" then return end
        local ok, result = pcall(function()
            if store[event] then return end
            local connection = event:Connect(safe(fn))
            if connection then
                store[event] = connection
                table.insert(store, connection)
            end
        end)
        if not ok then log(result) end
    end
    local function disconnect(store)
        each(store, function(conn)
            pcall(function() if conn and conn.Connected then conn:Disconnect() end end)
        end)
        table.clear(store)
    end
    local function dispose(object)
        if object then pcall(function() object:Destroy() end) end
    end
    unload = function(external)
        if closed then return end
        closed = true
        timer, dragging, slider = nil, nil, nil
        disconnect(transient)
        disconnect(permanent)
        if not external then dispose(gui) end
        gui = nil
    end
    local function new(class, parent, props)
        if not parent or closed or (class ~= "ScreenGui" and not alive()) then return nil end
        local object
        local ok, message = pcall(function()
            object = Instance.new(class)
            if not object then return end
            local index = 0
            for k, v in pairs(props or {}) do
                index = index + 1
                if index % 64 == 0 then task.wait(0.05) end
                if k and k ~= "Parent" and v ~= nil then object[k] = v end
            end
            object.Parent = parent
        end)
        if not ok then dispose(object) log(message) return nil end
        return object
    end
    -- A bounded, documented lookup prevents duplicate windows.
    local priorOK, prior = pcall(function() return PG:WaitForChild(stamp, 0.05) end)
    if priorOK and prior then return end
    gui = new("ScreenGui", PG, {Name=stamp, ResetOnSpawn=false, DisplayOrder=50,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    if not alive() then return end
    bind(permanent, gui, "Destroying", function() unload(true) end)
    local function round(o, r)
        if o and r and r > 0 then new("UICorner", o, {CornerRadius=UDim.new(0, r)}) end
    end
    local function outline(o, color)
        if o then new("UIStroke", o, {Color=color or border, Thickness=1, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
    end
    local function rect(parent, id, x, y, w, h, color, radius)
        local box = new("Frame", parent, {Name=id or "Panel", Position=UDim2.fromOffset(x or 0,y or 0),
            Size=UDim2.fromOffset(w or 1,h or 1), BackgroundColor3=color or panel,
            BorderSizePixel=0, BackgroundTransparency=color and 0 or 1})
        round(box, radius)
        return box
    end
    local function text(parent, value, x, y, w, h, size, color, bold, align)
        return new("TextLabel", parent, {Name="Label", Text=tostring(value or "Unknown"),
            Position=UDim2.fromOffset(x or 0,y or 0), Size=UDim2.fromOffset(w or 1,h or 1),
            TextColor3=color or white, TextSize=size or 15, BackgroundTransparency=1,
            Font=bold and Enum.Font.BuilderSansBold or Enum.Font.BuilderSans,
            TextXAlignment=align or Enum.TextXAlignment.Left, TextWrapped=true})
    end
    local middle, right = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
    local function button(parent, id, title, x, y, w, h, bg, fg, fn, store)
        local b = new("TextButton", parent, {Name=id or "Button", Text=title or "",
            Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h),
            BackgroundColor3=bg or field, BackgroundTransparency=bg and 0 or 1,
            BorderSizePixel=0, TextColor3=fg or white, Font=Enum.Font.BuilderSansBold,
            TextSize=14, TextWrapped=true, AutoButtonColor=true})
        round(b, 8)
        if b and fn then bind(store or transient, b, "Activated", fn) end
        return b
    end
    local root = rect(gui,"Stage",0,0,1,1)
    if not root then unload() return end
    write(root,"Size",UDim2.fromScale(1,1))
    local win = rect(root,"Window",0,0,1162,720,black,17)
    if not win then unload() return end
    write(win,"AnchorPoint",Vector2.new(0.5,0.5))
    outline(win, amber)
    local scale = new("UIScale",win,{Scale=1})
    local header = rect(win,"Title",0,0,1162,72,side,16)
    local handle = rect(header,"Drag",0,0,400,66)
    write(handle,"Active",true)
    local logo = rect(handle,"Monogram",17,15,42,42,active,12)
    outline(logo,amber)
    text(logo,"XZ",0,0,42,42,19,amber,true,middle)
    text(handle,"KOJI XZ HUB",73,10,180,29,22,white,true)
    text(handle,"KING LEGACY  /  U11 PART 1",74,37,206,20,12,muted,true)
    local nav = new("ScrollingFrame",win,{Name="Navigation",BackgroundColor3=side,BorderSizePixel=0,
        Size=UDim2.fromOffset(258,625), CanvasSize=UDim2.fromOffset(0,616), ScrollBarThickness=3,
        ScrollBarImageColor3=amber, ScrollingDirection=Enum.ScrollingDirection.Y})
    round(nav,12)
    local page = rect(win,"Page",282,83,868,622,panel,12)
    local title = text(page,"",20,9,500,32,22,white,true)
    local count = text(page,"",20,43,500,22,14,muted)
    local theme = text(page,"",472,14,370,25,13,amber,true,right)
    local feed = text(page,"",372,40,470,23,13,muted,false,right)
    local body = new("ScrollingFrame",page,{Name="Controls",BorderSizePixel=0,
        BackgroundTransparency=1, Position=UDim2.fromOffset(12,80), Size=UDim2.fromOffset(844,532),
        CanvasSize=UDim2.fromOffset(0,0), ScrollBarThickness=4, ScrollBarImageColor3=amber,
        ScrollingDirection=Enum.ScrollingDirection.Y})
    if not (body and scale and handle and header and page and nav) then unload() return end
    local width, height, area, offsetX, offsetY = 1162,720,836,0,0
    local sx, sy, factor = 1162,720,1
    local render, layout, updateFeed
    local clockText, timerText, navButtons, navBadges, seaButtons = nil, nil, {}, {}, {}
    local focusKeys = {{2,"quest"},{4,"queue"},{5,"boss"}}
    local function stopTracks()
        each(focusKeys,function(pair) setState(pair[1],pair[2],false) end)
    end
    local function stopAll()
        stopTracks()
        timer, opened, slider, dragging = nil,nil,nil,nil
        notice = "Stopped all local activities"
        render(true)
    end
    local function current(key)
        local data, selections = catalog[sea], picked[sea]
        local list = data and key and data[key]
        if not (selections and list and list[1]) then return "Unknown" end
        local item = selections[key]
        return (item and table.find(list,item)) and item or list[1]
    end
    local function fmt(seconds)
        local total = math.max(0,math.floor(seconds or 0))
        return string.format("%02d:%02d:%02d",math.floor(total/3600),math.floor(total/60)%60,total%60)
    end
    local function focus()
        local parts = {}
        if getState(2,"quest") then table.insert(parts,current("quests")) end
        if getState(4,"queue") then table.insert(parts,(queues[sea] or {})[1] or "Unknown") end
        if getState(5,"boss") then table.insert(parts,current("bosses")) end
        if timer then table.insert(parts,"Timer: "..timer.name) end
        return #parts>0 and table.concat(parts," / ") or "Idle"
    end
    local function jump(i)
        if not i or not names[i] then return end
        tab, opened, notice, navOpen = i,nil,nil,false
        render(false)
    end
    local function changeSea(i)
        if not i or not catalog[i] then return end
        if sea~=i then
            stopTracks()
            sea,timer,opened,notice = i,nil,nil,nil
        end
        navOpen = false
        render(false)
    end
    -- Locked entries are labels. They never bind input callbacks.
    local function menu(t)
        local d, q = catalog[sea], queues[sea]
        local list, total, on = {}, 0, 0
        local function add(kind,name,key,val,fn)
            local entry = {kind=kind,name=name,key=key,val=val,fn=fn}
            table.insert(list,entry)
            if kind~="section" and kind~="info" and kind~="timer" then total=total+1 end
            if kind=="toggle" and getState(t,key) then on=on+1 end
        end
        local function section(s) add("section",s) end
        local function card(s,v) add("info",s,nil,v or "Unknown") end
        local function locked(s)
            each(words(s),function(v) add("locked",v) end)
        end
        local function toggle(name,key) add("toggle",name,key) end
        local function action(name,label,fn) add("action",name,nil,label,fn) end
        local function selectList(name,key)
            if d and key and d[key] then add("select",name,key,current(key)) end
        end
        local function bossInfo()
            local name = current("bosses")
            card(name,details[name] or "Unknown")
            if name=="Depth King" then card("Drops",table.concat(drops,", ")) end
        end
        if not (d and q and picked[sea]) then return list,total,on end
        if t==1 then
            section("SYSTEM OVERVIEW")
            card("Current Sea","Detecting Sea...")
            card("Preview",string.format("Sea %d   /   %d bosses   /   %d islands   /   %d materials",sea,#d.bosses,#d.islands,#d.items))
            card("Player level / Unlocked Seas","Unknown / Unknown")
            card("Activity",focus())
            section("SEA "..sea.."   /   QUICK ACCESS")
            action(current("bosses"),"Boss details",function() jump(5) end)
            action("Material queue  /  "..#q,"Open queue",function() jump(4) end)
            action("Daily quests","View quests",function() jump(2) end)
            section("SESSION")
            card("Display name",read(LP,"DisplayName","Unknown"))
            card("Environment",location)
            card("Integration","Local tracking only. Live game actions are disabled.")
        elseif t==2 then
            section("LEVEL & STATS")
            locked("Auto Level + Unlock Sea (BETA)|Auto Add Melee Stats|Auto Add Sword Stats|Auto Add Fruit Stats|Auto Add Health Stats")
            section("DAILY QUESTS")
            selectList("Choose quest","quests")
            toggle("Track selected quest locally","quest")
            locked("Auto Daily Quest|Auto All Daily Quest")
            section("COLLECTION & EVENTS")
            if table.find(d.items,"Pearl") then locked("Auto Collect Pearl|Auto Hop - Pearl") end
            locked("Auto Conquest|Auto Hop - Conquest|Auto Fishing|Save Spot")
        elseif t==3 then
            section("HALLOWEEN")
            if table.find(d.islands,"Halloween Island") then
                action("Halloween Island","Select island",function()
                    local p=picked[sea]
                    if p then p.islands="Halloween Island" jump(7) end
                end)
            else
                card("Island","Unknown")
            end
            if sea==2 then
                action("Jack o'Lantern","Boss details",function()
                    local p=picked[sea]
                    if p then p.bosses="Jack o'Lantern" jump(5) end
                end)
            elseif sea==3 then
                action("Candy","Select item",function()
                    local p=picked[sea]
                    if p then p.items="Candy" jump(4) end
                end)
            end
            locked("Event integration")
        elseif t==4 then
            section("MATERIALS  /  SEA "..sea)
            selectList("Material","items")
            action("Add selected material","Add to queue",function()
                local item = current("items")
                if not table.find(d.items,item) then return end
                if table.find(q,item) then notice="Already queued: "..item
                else table.insert(q,item) notice="Added: "..item end
                render(true)
            end)
            toggle("Track queue locally","queue")
            locked("Auto Material Farm")
            section("QUEUE  /  "..#q..(#q==1 and " ITEM" or " ITEMS"))
            if #q==0 then card("Queue","Empty") end
            each(q,function(v,i)
                action(string.format("%02d   %s",i,v),"Remove",function()
                    if q[i]~=v then return end
                    table.remove(q,i)
                    if #q==0 then setState(4,"queue",false) end
                    notice="Removed: "..v
                    render(true)
                end)
            end)
            if #q>0 then
                action("Clear this Sea's queue","Clear",function()
                    table.clear(q)
                    setState(4,"queue",false)
                    notice="Queue cleared"
                    render(false)
                end)
            end
        elseif t==5 then
            section("BOSS TARGET  /  SEA "..sea)
            selectList("Boss","bosses")
            toggle("Track selected boss locally","boss")
            locked("Auto Boss Fight")
            if sea==2 then locked("Auto Hop - Hydra / Sea King") end
            section("CATALOG")
            bossInfo()
            action("Spawn status","Boss Live",function() jump(6) end)
        elseif t==6 then
            local boss = current("bosses")
            section("MANUAL TIMER  /  SEA "..sea)
            selectList("Boss","bosses")
            card("Live status","Unknown")
            if duration[boss] then
                action("Interval from now  /  "..fmt(duration[boss]),timer and "Restart timer" or "Start timer",function()
                    local seconds = duration[boss]
                    if not seconds then return end
                    timer={name=boss,ends=os.clock()+seconds}
                    render(true)
                end)
            else card("Interval",details[boss] or "Unknown") end
            if timer then
                add("timer",timer.name,nil,fmt(timer.ends-os.clock()))
                action("Local reminder only","Cancel timer",function() timer=nil render(true) end)
            end
            locked("Live spawn detection")
            section("BOSSES  /  INTERVAL AND LIVE STATUS")
            each(d.bosses,function(v) card(v,(details[v] or "Unknown").."  /  Unknown") end)
        elseif t==7 then
            section("ISLANDS  /  SEA "..sea)
            selectList("Island","islands")
            locked("Travel to island")
            card("Island directory",table.concat(d.islands,", "))
            card("Current Sea","Detecting Sea...")
            card("Unlocked Seas","Unknown")
        elseif t==8 then
            section("DUNGEON")
            locked("Auto Dungeon|Dungeon TP|Dungeon Kill|Dungeon Skill")
            card("Dungeon status","Unknown")
        elseif t==9 then
            section("UPGRADES & UNLOCKS")
            if sea==3 then
                selectList("Fighting style","styles")
                selectList("Race","races")
                card("Rollable","Human, Animal, Fish, Angel")
                card("Quest-unlocked","Demon, Sea Beast")
            end
            locked("Auto Race Upgrade|Auto Melee Upgrade|Auto Roll Passive")
            section("CRAFTING")
            locked("Auto Craft - Dreadbroom|Auto Craft - True Muramasa|Auto Craft - Diamond Key")
        elseif t==10 then
            section("SHOP / FRUIT")
            if sea==3 then
                selectList("Fruit","fruits")
                card("Erebus","Mythical / New")
                card("Dragon","Reworked to Mythical")
                card("Demon / Dough","Unknown")
            else card("Fruit catalog","Unknown") end
            locked("Auto Buy Fruit|Auto Buy Key")
        elseif t==11 then
            section("PLAYERS & ESP")
            card("Local player",read(LP,"Name","Unknown"))
            locked("Player ESP|Movement")
        elseif t==12 then
            section("SERVER & TRAVEL")
            card("Target universe","1451439645")
            card("Start place","4520749081")
            card("Session",location)
            action("Sea "..sea.." island directory","Open islands",function() jump(7) end)
            locked("Auto Server Hop|Sea travel")
        elseif t==13 then
            section("WEBHOOK")
            card("Network","No outgoing requests. No webhook address is stored.")
            locked("Webhook delivery|Test webhook")
        elseif t==14 then
            section("ACTIVITIES")
            toggle("Smart Activity Manager","manager")
            card("Policy",getState(14,"manager") and "One local tracker at a time. A manual timer can run separately." or "Multiple local trackers are allowed.")
            action("Stop trackers and timers","Stop All",stopAll)
            section("WORKSPACE")
            action("Return to default preview","Sea 3",function() changeSea(3) end)
            action("Remove UI and events","Unload",function() unload(false) end)
        elseif t==15 then
            section("DISPLAY")
            toggle("Show session clock","clock")
            toggle("High contrast labels","contrast")
            add("slider","Window scale","scale",percent)
            action("Restore centered layout","Reset view",function()
                offsetX,offsetY,percent=0,0,100
                layout()
                render(true)
            end)
            action("Minimize to launcher","Minimize",function()
                collapsed=true
                layout()
            end)
            card("Shortcut","Right Shift toggles the window. Drag the title to move it.")
        end
        return list,total,on
    end
    local function pressSea(value)
        return function() changeSea(value) end
    end
    each({1,2,3},function(i)
        seaButtons[i]=button(header,"Sea"..i,"Sea "..i,0,0,78,38,field,white,pressSea(i),permanent)
    end)
    local stop=button(header,"StopAll","Stop All",0,0,110,38,amber,black,stopAll,permanent)
    local switch=button(header,"Menu","Tabs",0,0,68,38,active,amber,function()
        navOpen=not navOpen
        render(true)
    end,permanent)
    local function minimize()
        collapsed=not collapsed
        dragging,slider=nil,nil
        layout()
    end
    local hide=button(header,"Minimize","-",0,0,38,38,field,white,minimize,permanent)
    local exit=button(header,"Unload","X",0,0,38,38,field,white,function() unload(false) end,permanent)
    local launcher=button(root,"Restore","XZ  /  OPEN",16,16,122,44,black,amber,minimize,permanent)
    outline(launcher,amber)
    clockText=text(header,"",306,15,110,42,15,amber,true,middle)
    each(names,function(name,i)
        local b=button(nav,"Tab"..i,"",8,8+(i-1)*40,242,37,nil,white,function() jump(i) end,permanent)
        navButtons[i]=b
        if b then
            text(b,string.format("%02d",i),9,0,26,37,12,amber,true)
            text(b,name,38,0,161,37,14,white,true)
            navBadges[i]=text(b,"0",202,0,34,37,13,muted,true,middle)
        end
    end)
    local function position(o,x,y,w,h)
        write(o,"Position",UDim2.fromOffset(x,y))
        if w and h then write(o,"Size",UDim2.fromOffset(w,h)) end
    end
    local function move()
        local dx,dy=math.max(0,(sx-width*factor)/2),math.max(0,(sy-height*factor)/2)
        offsetX=math.clamp(offsetX,-dx,dx)
        offsetY=math.clamp(offsetY,-dy,dy)
        write(win,"Position",UDim2.new(0.5,offsetX,0.5,offsetY))
    end
    layout=function()
        if not alive() then return end
        local viewport=read(root,"AbsoluteSize")
        if viewport and viewport.X>0 and viewport.Y>0 then sx,sy=viewport.X,viewport.Y end
        compact=sx<720 or sy<440 or sx/sy<1.1
        width=compact and (sx>sy and 826 or 480) or 1162
        height=compact and (sx>sy and 492 or 780) or 720
        factor=math.max(0.02,math.min(1,(sx-12)/width,(sy-12)/height)*percent/100)
        write(win,"Size",UDim2.fromOffset(width,height))
        write(scale,"Scale",factor)
        write(win,"Visible",not collapsed)
        write(launcher,"Visible",collapsed)
        write(switch,"Visible",compact)
        write(clockText,"Visible",not compact and getState(15,"clock"))
        if not compact then navOpen=false end
        write(nav,"CanvasPosition",Vector2.new(0,0))
        local top=compact and 130 or 83
        local pw=compact and width-24 or width-294
        local ph=height-top-12
        area=pw-32
        position(header,0,0,width,compact and 120 or 72)
        position(handle,0,0,compact and width-115 or 290,70)
        position(exit,width-54,16,38,38)
        position(hide,width-100,16,38,38)
        position(stop,compact and width-125 or width-229,compact and 73 or 16,109,38)
        position(switch,16,73,62,38)
        each(seaButtons,function(b,i)
            position(b,(compact and 88 or width-500)+(i-1)*84,compact and 73 or 16,78,38)
        end)
        write(nav,"Visible",not compact or navOpen)
        write(page,"Visible",not navOpen)
        position(nav,compact and math.floor((width-258)/2) or 12,top,258,ph)
        position(page,compact and 12 or 282,top,pw,ph)
        position(title,18,10,pw-166,28)
        position(count,18,41,190,24)
        position(theme,pw-157,12,140,22)
        position(feed,compact and 14 or 214,compact and 64 or 40,compact and pw-28 or pw-232,compact and 37 or 30)
        position(body,12,compact and 108 or 80,pw-24,ph-(compact and 120 or 92))
        move()
    end
    updateFeed=function()
        local summary=notice or focus()
        if compact and getState(15,"clock") then summary=fmt(os.clock()-started).."  /  "..summary end
        write(feed,"Text",summary)
        if getState(15,"clock") then write(clockText,"Text",fmt(os.clock()-started)) end
        if timer and timerText then
            local left=timer.ends-os.clock()
            write(timerText,"Text",left>0 and fmt(left) or "Elapsed / live status unknown")
        end
    end
    local function toggle(key)
        if not key or not state[tab] then return end
        local value=not getState(tab,key)
        if value and key=="queue" and #(queues[sea] or {})==0 then
            notice="Add a material first"
            updateFeed()
            return
        end
        if value and ((tab==14 and key=="manager") or ((tab==2 or tab==4 or tab==5) and getState(14,"manager"))) then
            stopTracks()
        end
        setState(tab,key,value)
        notice=nil
        if tab==15 then layout() end
        render(true)
    end
    local function pointer(io)
        local kind=read(io,"UserInputType")
        return kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.Touch
    end
    local function sliderValue(io,track)
        local pos,origin,dims=read(io,"Position"),read(track,"AbsolutePosition"),read(track,"AbsoluteSize")
        if not (pos and origin and dims and dims.X>0) then return percent end
        local x=math.clamp((pos.X-origin.X)/dims.X,0,1)
        return 70+5*math.floor(x*6+0.5)
    end
    local function sliderPreview()
        local s=slider
        if not s then return end
        local n=sliderValue(s.last,s.bar)
        if n~=s.value then
            s.value=n
            write(s.valueLabel,"Text",n.."%")
            write(s.fill,"Size",UDim2.new((n-70)/30,0,0,6))
            write(s.knob,"Position",UDim2.new((n-70)/30,-7,0,12))
        end
    end
    local function makeSlider(box)
        local w=math.min(260,area-220)
        local label=text(box,percent.."%",area-67,0,53,54,14,amber,true,right)
        local bar=rect(box,"ScaleTrack",area-w-87,8,w,38)
        write(bar,"Active",true)
        rect(bar,"Rail",0,16,w,6,border,3)
        local fill=rect(bar,"Value",0,16,w*(percent-70)/30,6,amber,3)
        local knob=rect(bar,"Thumb",w*(percent-70)/30-7,12,14,14,white,7)
        bind(transient,bar,"InputBegan",function(io)
            if not pointer(io) then return end
            dragging=nil
            slider={first=io,last=io,bar=bar,valueLabel=label,fill=fill,knob=knob}
            sliderPreview()
        end)
    end
    local function draw(entry,y)
        if not (entry and body and alive()) then return y end
        local kind,key=entry.kind,entry.key
        local secondary=getState(15,"contrast") and white or muted
        if kind=="section" then
            rect(body,"Marker",4,y+11,4,14,amber,2)
            text(body,entry.name,18,y,area-25,36,13,amber,true)
            return y+38
        end
        if kind=="info" or kind=="timer" then
            local value=tostring(entry.val or "Unknown")
            local h=42+math.max(1,math.ceil(#value/math.max(15,math.floor((area-32)/9))))*20
            local box=rect(body,"Info",0,y,area,h,side,10)
            text(box,entry.name,15,6,area-30,21,13,secondary,true)
            local line=text(box,value,15,28,area-30,h-34,15,kind=="timer" and amber or white,false)
            if kind=="timer" then timerText=line end
            return y+h+7
        end
        local box=rect(body,"Control",0,y,area,54,row,10)
        if not box then return y end
        local w=kind=="select" and math.min(345,math.floor(area*0.60)) or 158
        if kind=="toggle" then w=84 end
        if kind=="slider" then w=math.min(260,area-220)+100 end
        if kind=="locked" then w=math.min(244,math.floor(area*0.5)) end
        text(box,entry.name,15,0,area-w-31,54,15,kind=="locked" and muted or white,true)
        local x=area-w-11
        if kind=="locked" then
            local disabled=rect(box,"Unavailable",x,9,w,36,field,8)
            text(disabled,"Integration Required",4,0,w-8,36,13,secondary,false,middle)
        elseif kind=="toggle" then
            local enabled=getState(tab,key)
            local pill=button(box,"Toggle_"..key,enabled and "ON" or "OFF",x,9,w,36,enabled and amber or field,enabled and black or secondary,function() toggle(key) end)
            outline(pill,enabled and amber or border)
        elseif kind=="action" then
            button(box,"Action",entry.val,x,9,w,36,active,amber,entry.fn)
        elseif kind=="slider" then
            makeSlider(box)
        elseif kind=="select" and key then
            local list=catalog[sea] and catalog[sea][key]
            local expanded=opened==key
            local b=button(box,"Select_"..key,entry.val..(expanded and "   -" or "   +"),x,7,w,40,field,white,function()
                if opened==key then opened=nil else opened=key end
                notice=nil
                render(true)
            end)
            outline(b,expanded and amber or border)
            if expanded and list then
                each(list,function(item)
                    y=y+46
                    local chosen=item==entry.val
                    button(body,"Option",item,12,y+10,area-24,42,chosen and active or field,chosen and amber or white,function()
                        local p=picked[sea]
                        if not (p and table.find(list,item)) then return end
                        p[key]=item
                        opened,notice=nil,nil
                        render(false)
                    end)
                end)
            end
        end
        return y+61
    end
    render=function(keepScroll)
        if not alive() then return end
        local saved=keepScroll and read(body,"CanvasPosition") or nil
        slider,timerText=nil,nil
        disconnect(transient)
        body:ClearAllChildren()
        write(nav,"Visible",not compact or navOpen)
        write(page,"Visible",not navOpen)
        write(switch,"Text",navOpen and "Back" or "Tabs")
        write(title,"Text",names[tab] or "Unknown")
        write(theme,"Text","SEA "..sea.."  /  PREVIEW")
        each(seaButtons,function(b,i)
            write(b,"BackgroundColor3",i==sea and amber or field)
            write(b,"TextColor3",i==sea and black or muted)
        end)
        local y=0
        each(names,function(_,i)
            local entries,n,m=menu(i)
            local b=navButtons[i]
            write(b,"BackgroundColor3",active)
            write(b,"BackgroundTransparency",tab==i and 0 or 1)
            write(navBadges[i],"Text",tostring(m).."/"..tostring(n))
            write(navBadges[i],"TextColor3",m>0 and amber or muted)
            if i==tab then
                write(count,"Text",n.." functions "..utf8.char(183).." "..m.." on")
                each(entries,function(entry) y=draw(entry,y) end)
            end
        end)
        write(body,"CanvasSize",UDim2.fromOffset(0,y+8))
        write(body,"CanvasPosition",saved or Vector2.new(0,0))
        updateFeed()
    end
    local function follows(first,io)
        if not (first and io) then return false end
        return first==io or (read(first,"UserInputType")==Enum.UserInputType.MouseButton1 and
            read(io,"UserInputType")==Enum.UserInputType.MouseMovement)
    end
    bind(permanent,handle,"InputBegan",function(io)
        local pos=read(io,"Position")
        if pointer(io) and pos then
            slider=nil
            dragging={first=io,at=pos,x=offsetX,y=offsetY}
        end
    end)
    bind(permanent,input,"InputChanged",function(io)
        if dragging and follows(dragging.first,io) then
            local pos=read(io,"Position")
            if not pos then return end
            offsetX=dragging.x+pos.X-dragging.at.X
            offsetY=dragging.y+pos.Y-dragging.at.Y
            move()
        elseif slider and follows(slider.first,io) then
            slider.last=io
        end
    end)
    bind(permanent,input,"InputEnded",function(io)
        local function released(first)
            if not (first and io) then return false end
            return first==io or (read(first,"UserInputType")==Enum.UserInputType.MouseButton1 and
                read(io,"UserInputType")==Enum.UserInputType.MouseButton1)
        end
        if dragging and released(dragging.first) then dragging=nil end
        if slider and released(slider.first) then
            if read(io,"Position") then slider.last=io end
            sliderPreview()
            percent=slider.value or percent
            slider=nil
            layout()
        end
    end)
    bind(permanent,input,"InputBegan",function(io,processed)
        if not processed and read(io,"KeyCode")==Enum.KeyCode.RightShift then minimize() end
    end)
    bind(permanent,input,"WindowFocusReleased",function()
        dragging,slider=nil,nil
        if tab==15 then render(true) end
    end)
    local elapsed=0
    bind(permanent,run,"Heartbeat",function(dt)
        if not gui or not gui.Parent then return end
        elapsed=elapsed+(tonumber(dt) or 0)
        if elapsed<0.1 then return end
        elapsed=0
        local size=read(root,"AbsoluteSize")
        if size and size.X>0 and size.Y>0 and (size.X~=sx or size.Y~=sy) then
            dragging,slider=nil,nil
            layout()
            render(true)
        end
        if not collapsed then
            if slider then sliderPreview() end
            updateFeed()
        end
    end)
    local ok, problem = pcall(function()
        layout()
        render(false)
    end)
    if not ok then unload(false) log(problem) end
end)
if not success then warn("[KOJI XZ HUB] Error: " .. tostring(err)) end
