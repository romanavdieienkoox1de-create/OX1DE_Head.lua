-- OX1DE Hub v5.0 | UI preview and configuration
-- Single-file client GUI: no camera lock, player scanning, collisions or character modifications.
-- This version intentionally separates UI controls from unverified gameplay logic.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local player=Players.LocalPlayer
if not player then return end
local playerGui=player:WaitForChild("PlayerGui")
local ENV=(type(getgenv)=="function" and getgenv()) or _G
if type(ENV.OX1DE_V5_CLEANUP)=="function" then pcall(ENV.OX1DE_V5_CLEANUP) end
local old=playerGui:FindFirstChild("OX1DE_HUB_V5")
if old then old:Destroy() end

local C={
 bg=Color3.fromRGB(11,12,15),panel=Color3.fromRGB(19,20,24),
 card=Color3.fromRGB(30,31,36),hover=Color3.fromRGB(42,44,51),
 border=Color3.fromRGB(73,76,84),white=Color3.fromRGB(248,248,251),
 gray=Color3.fromRGB(158,161,170),red=Color3.fromRGB(248,61,75),
 green=Color3.fromRGB(72,212,129)
}
local defaults={
 AllESP=false,NameESP=false,UsernameESP=false,DistanceESP=false,WeaponESP=false,
 SkeletonESP=false,OutlineESP=false,BoxESP=false,HealthBar=false,PumpkinESP=false,
 TeamCheck=false,Aim=false,VisibilityCheck=true,PlayerCheck=true,
 TargetPart="Head",AimSpeed=0.35,FOV=false,FOVRadius=120,
 Crosshair=false,CrosshairSize=18,Fly=false,FlySpeed=40,Noclip=false,
 WalkSpeed=16,JumpPower=50,TextSize=13,EspOpacity=1,MaxDistance=300,
 MenuSize=15,Language="RU",Theme="Dark",BackgroundOpacity=1,Animations=true,
 AnimationSpeed=0.2,Indicators=true,PerformanceMode=false,FPSCounter=false
}
local state={}
for k,v in pairs(defaults) do state[k]=v end
local binds={Aim="R",Fly="X",Noclip="Z"}
local configFile="OX1DE_Hub_v5_settings.json"
local function readSaved()
 local stored
 if type(readfile)=="function" then
  local ok,raw=pcall(readfile,configFile)
  if ok and type(raw)=="string" then
   local parsed,value=pcall(function() return HttpService:JSONDecode(raw) end)
   if parsed and type(value)=="table" then stored=value end
  end
 end
 if not stored and type(ENV.OX1DE_V5_CONFIG)=="table" then stored=ENV.OX1DE_V5_CONFIG end
 if not stored then return end
 if type(stored.state)=="table" then
  for k,v in pairs(stored.state) do
   if defaults[k]~=nil and type(v)==type(defaults[k]) and (type(v)~="number" or v==v) then
    state[k]=v
   end
  end
 end
 if type(stored.binds)=="table" then
  for k,_ in pairs(binds) do
   local v=stored.binds[k]
   if type(v)=="string" and v~="RightShift" and Enum.KeyCode[v] then binds[k]=v end
  end
 end
end
readSaved()
-- A freshly loaded preview never silently activates gameplay functions.
for _,k in ipairs({"Aim","AllESP","Fly","Noclip"}) do state[k]=false end
state.MenuSize=math.clamp(math.floor(state.MenuSize),0,23)
-- Upgrade old tiny scale from v5 preview; afterwards user may select any size.
if state.MenuSize==7 and not (type(ENV.OX1DE_V5_CONFIG)=="table" and ENV.OX1DE_V5_CONFIG.formatVersion==2) then state.MenuSize=15 end
if state.Language~="RU" and state.Language~="EN" then state.Language="RU" end
state.FOVRadius=math.clamp(state.FOVRadius,40,350)
local function save()
 local data={state={},binds={},formatVersion=2}
 for k,v in pairs(state) do data.state[k]=v end
 for k,v in pairs(binds) do data.binds[k]=v end
 ENV.OX1DE_V5_CONFIG=data
 if type(writefile)=="function" then
  local ok,json=pcall(function() return HttpService:JSONEncode(data) end)
  if ok then pcall(writefile,configFile,json) end
 end
end
local live=true
local connections={}
local tempConnections={}
local function track(signal,fn,page)
 local con=signal:Connect(fn)
 table.insert(page and tempConnections or connections,con)
 return con
end
local function clearPage()
 for _,c in ipairs(tempConnections) do c:Disconnect() end
 table.clear(tempConnections)
end
local function make(class,parent,props)
 local obj=Instance.new(class)
 for k,v in pairs(props or {}) do obj[k]=v end
 obj.Parent=parent
 return obj
end
local function corner(obj,r)
 make("UICorner",obj,{CornerRadius=UDim.new(0,r)})
 return obj
end
local function outline(obj,col)
 return make("UIStroke",obj,{Color=col or C.border,Transparency=.15,Thickness=1})
end
local function tween(obj,changes,t)
 if not live or not obj or not obj.Parent then return end
 if state.Animations then
  TweenService:Create(obj,TweenInfo.new(t or state.AnimationSpeed,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),changes):Play()
 else
  for k,v in pairs(changes) do obj[k]=v end
 end
end
local function label(parent,str,size,color,bold)
 return make("TextLabel",parent,{
  BackgroundTransparency=1,Text=str,TextColor3=color or C.white,
  TextSize=size,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
  TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd
 })
end
local ru={
 ["Player"]="Игрок",["Visual"]="Визуал",["Combat"]="Комбат",["Setting"]="Настройки",
 ["Movement modes"]="Движение",["Information"]="Информация",["ESP Control"]="ESP",
 ["Display"]="Отображение",["Aim Control"]="Управление Aim",["Target Part"]="Точка наведения",
 ["Smoothness"]="Плавность",["Red FOV overlay"]="Красный FOV",["Interface"]="Интерфейс",
 ["Configuration"]="Конфигурация",["Fly"]="Полёт",["Fly Speed"]="Скорость полёта",
 ["Noclip"]="Ноуклип",["Walk Speed"]="Скорость ходьбы",["Jump Power"]="Высота прыжка",
 ["FPS Counter"]="Счётчик FPS",["All ESP"]="Все ESP",["Name ESP"]="Имя",
 ["Username ESP"]="Имя аккаунта",["Distance ESP"]="Дистанция",["Weapon ESP"]="Оружие",
 ["Skeleton ESP"]="Скелет",["Outline ESP"]="Контур",["Box ESP"]="Рамка",
 ["Health Bar"]="Здоровье",["Pumpkin ESP"]="Тыквы",["Team Colors"]="Цвета команд",
 ["Text Size"]="Размер текста",["Opacity"]="Прозрачность",["Max Distance"]="Макс. дистанция",
 ["Enable Aim"]="Включить Aim",["Visibility Check"]="Проверка стен",
 ["Team Check"]="Проверка команд",["Player Check"]="Проверка игроков",
 ["Aim At"]="Цель",["Aim Speed"]="Скорость Aim",["Show Red FOV"]="Красный FOV",
 ["FOV Radius"]="Радиус FOV",["Crosshair"]="Прицел",["Crosshair Size"]="Размер прицела",
 ["Menu Size 0–23"]="Размер меню 0–23",["Theme"]="Тема",
 ["Background Opacity"]="Прозрачность окна",["UI Animations"]="Анимации",
 ["Animation Speed"]="Скорость анимаций",["Show Indicators"]="Индикаторы",
 ["Performance Mode"]="Режим производительности",["Head"]="Голова",
 ["Body"]="Тело",["Legs"]="Ноги",["Dark"]="Тёмная",["Light"]="Светлая",
 ["RESET CONFIGURATION"]="СБРОСИТЬ НАСТРОЙКИ",
 ["Movement controls and player information"]="Движение и данные персонажа",
 ["Overlays and player labels"]="Подписи и визуальные настройки",
 ["Aim settings · precise control"]="Управление Aim и FOV",
 ["Interface, binds and configuration"]="Оформление, бинды и сохранение"
}
local function tr(str)
 if state.Language=="RU" then return ru[str] or str end
 return str
end
local gui=make("ScreenGui",playerGui,{
 Name="OX1DE_HUB_V5",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=110,
 ZIndexBehavior=Enum.ZIndexBehavior.Sibling
})
local circle=corner(make("Frame",gui,{
 AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
 Size=UDim2.fromOffset(240,240),BackgroundTransparency=1,Visible=false
}),9999)
make("UIStroke",circle,{Color=C.red,Thickness=2.4})
local cross=make("Frame",gui,{
 AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
 Size=UDim2.fromOffset(18,18),BackgroundTransparency=1,Visible=false
})
local crossLine1=make("Frame",cross,{
 AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
 Size=UDim2.fromOffset(18,2),BackgroundColor3=C.white,BorderSizePixel=0
})
local crossLine2=make("Frame",cross,{
 AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
 Size=UDim2.fromOffset(2,18),BackgroundColor3=C.white,BorderSizePixel=0
})
local fpsLabel=label(gui,"FPS: --",12,C.white,true)
fpsLabel.Position=UDim2.new(1,-100,0,12)
fpsLabel.Size=UDim2.fromOffset(88,24)
fpsLabel.Visible=false
local function updateOverlay()
 circle.Visible=state.FOV
 circle.Size=UDim2.fromOffset(state.FOVRadius*2,state.FOVRadius*2)
 cross.Visible=state.Crosshair
 cross.Size=UDim2.fromOffset(state.CrosshairSize,state.CrosshairSize)
 crossLine1.Size=UDim2.fromOffset(state.CrosshairSize,2)
 crossLine2.Size=UDim2.fromOffset(2,state.CrosshairSize)
 fpsLabel.Visible=state.FPSCounter
end
local main=corner(make("CanvasGroup",gui,{
 Name="MainWindow",AnchorPoint=Vector2.new(0,.5),
 Position=UDim2.new(0,18,.5,0),Size=UDim2.fromOffset(930,610),
 BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true,
 GroupTransparency=0
}),18)
outline(main)
local scale=make("UIScale",main,{Scale=1})
local function calcScale()
 local viewport=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
 local requested=.35+state.MenuSize*(.65/23)
 local fit=math.min((viewport.X-36)/930,(viewport.Y-36)/610)
 return math.clamp(math.min(requested,fit),.19,1.03)
end
local function refreshScale(animateIt)
 local v=calcScale()
 if animateIt then tween(scale,{Scale=v},.18) else scale.Scale=v end
end
refreshScale(false)
local header=make("Frame",main,{Size=UDim2.new(1,0,0,70),BackgroundColor3=C.panel,BorderSizePixel=0})
local headTitle=label(header,"▢  OX1DE Hub",24,C.white,true)
headTitle.Position=UDim2.fromOffset(24,15);headTitle.Size=UDim2.fromOffset(320,40)
local version=label(header,"v5.1  UI",11,C.gray,true)
version.Position=UDim2.fromOffset(325,22);version.Size=UDim2.fromOffset(110,28)
local langButton=corner(make("TextButton",header,{Position=UDim2.new(1,-112,0,17),Size=UDim2.fromOffset(49,34),BackgroundColor3=C.card,Text=state.Language,TextColor3=C.white,TextSize=13,Font=Enum.Font.GothamBold,AutoButtonColor=false}),9)
outline(langButton)
local topBorder=make("Frame",header,{Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BorderSizePixel=0,BackgroundColor3=C.border})
local close=corner(make("TextButton",header,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-18,0,16),Size=UDim2.fromOffset(36,35),BackgroundColor3=C.card,Text="×",TextColor3=C.white,TextSize=22,Font=Enum.Font.GothamBold,AutoButtonColor=false}),9)
local left=make("Frame",main,{Position=UDim2.fromOffset(0,70),Size=UDim2.new(0,218,1,-70),BackgroundColor3=C.panel,BorderSizePixel=0})
make("Frame",left,{Position=UDim2.new(1,-1,0,0),Size=UDim2.new(0,1,1,0),BackgroundColor3=C.border,BorderSizePixel=0})
local cap=label(left,"N A V I G A T I O N",10,C.gray,true)
cap.Position=UDim2.fromOffset(19,20);cap.Size=UDim2.fromOffset(184,20)
local footer=label(left,"RIGHTSHIFT  •  MENU",10,C.gray,true)
footer.Position=UDim2.new(0,20,1,-41);footer.Size=UDim2.fromOffset(194,22)
local content=make("Frame",main,{Position=UDim2.fromOffset(218,70),Size=UDim2.new(1,-218,1,-70),BackgroundTransparency=1})
local heading=label(content,"Combat",26,C.white,true)
heading.Position=UDim2.fromOffset(27,19);heading.Size=UDim2.fromOffset(370,38)
local sub=label(content,"Aim settings · precise control",12,C.gray)
sub.Position=UDim2.fromOffset(28,55);sub.Size=UDim2.fromOffset(420,22)
local scroll=make("ScrollingFrame",content,{
 Position=UDim2.fromOffset(24,89),Size=UDim2.new(1,-49,1,-104),
 CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,
 BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
 ScrollBarImageColor3=C.border
})
make("UIListLayout",scroll,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
make("UIPadding",scroll,{PaddingBottom=UDim.new(0,15)})
local pageOrder=0
local function nextOrder() pageOrder=pageOrder+1 return pageOrder end
local function group(str)
 local a=make("Frame",scroll,{Size=UDim2.new(1,-6,0,20),BackgroundTransparency=1,LayoutOrder=nextOrder()})
 local b=label(a,string.upper(tr(str)),11,C.gray,true)
 b.Position=UDim2.fromOffset(2,1);b.Size=UDim2.new(1,-10,0,18)
end
local function row(name,desc,height)
 local r=corner(make("Frame",scroll,{
  Size=UDim2.new(1,-6,0,height or 49),LayoutOrder=nextOrder(),
  BackgroundColor3=C.card,BorderSizePixel=0
 }),9)
 outline(r)
 local t=label(r,tr(name),14,C.white,true)
 t.Position=UDim2.fromOffset(18,7)
 t.Size=UDim2.new(.61,-24,1,-14)
 t.TextYAlignment=Enum.TextYAlignment.Center
 track(r.MouseEnter,function() tween(r,{BackgroundColor3=C.hover},.15) end,true)
 track(r.MouseLeave,function() tween(r,{BackgroundColor3=C.card},.15) end,true)
 return r
end
local function toggle(name,desc,key,callback)
 local r=row(name,desc)
 local b=corner(make("TextButton",r,{
  AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-16,.5,0),
  Size=UDim2.fromOffset(48,27),Text="",BackgroundColor3=C.border,AutoButtonColor=false
 }),14)
 local dot=corner(make("Frame",b,{Position=UDim2.fromOffset(4,4),Size=UDim2.fromOffset(19,19),BackgroundColor3=C.white,BorderSizePixel=0}),10)
 local led=corner(make("Frame",r,{Position=UDim2.fromOffset(5,25),Size=UDim2.fromOffset(6,11),BackgroundColor3=C.red,BorderSizePixel=0}),5)
 local function paint()
  local on=state[key]
  led.BackgroundColor3=state.Indicators and (on and C.green or C.red) or C.card
  tween(b,{BackgroundColor3=on and C.green or C.red},.14)
  tween(dot,{Position=UDim2.fromOffset(on and 25 or 4,4),BackgroundColor3=C.white},.14)
 end
 track(b.MouseButton1Click,function()
  state[key]=not state[key]
  if callback then callback(state[key]) end
  paint();save()
 end,true)
 paint()
 return r
end
local function bindToggle(name,desc,key)
 local r=toggle(name,desc,key)
 local b=corner(make("TextButton",r,{
  AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-79,.5,0),
  Size=UDim2.fromOffset(48,30),Text=binds[key] or "—",
  TextColor3=C.white,TextSize=12,Font=Enum.Font.GothamBold,BackgroundColor3=C.bg,
  AutoButtonColor=false
 }),8)
 local waiting=false
 track(b.MouseButton1Click,function() waiting=true;b.Text="..." end,true)
 track(UIS.InputBegan,function(input)
  if not waiting or input.UserInputType~=Enum.UserInputType.Keyboard then return end
  waiting=false
  if input.KeyCode~=Enum.KeyCode.RightShift and input.KeyCode~=Enum.KeyCode.Escape and input.KeyCode~=Enum.KeyCode.Unknown then
   binds[key]=input.KeyCode.Name
   save()
  end
  b.Text=binds[key]
 end,true)
end
local function slider(name,desc,key,min,max,dec,callback)
 local r=row(name,desc,65)
 local val=label(r,"",12,C.white,true)
 val.Position=UDim2.new(1,-67,0,7);val.Size=UDim2.fromOffset(52,21)
 local trackbar=corner(make("TextButton",r,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-18,.5,13),Size=UDim2.fromOffset(195,6),Text="",BackgroundColor3=C.border,AutoButtonColor=false}),5)
 local fill=corner(make("Frame",trackbar,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.white,BorderSizePixel=0}),5)
 local knob=corner(make("Frame",trackbar,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(0,.5),Size=UDim2.fromOffset(14,14),BackgroundColor3=C.white,BorderSizePixel=0}),8)
 local drag=false
 local function set(v,persist)
  local ten=10^dec
  state[key]=math.floor(math.clamp(v,min,max)*ten+.5)/ten
  local percent=(state[key]-min)/(max-min)
  fill.Size=UDim2.fromScale(percent,1)
  knob.Position=UDim2.fromScale(percent,.5)
  val.Text=string.format("%."..dec.."f",state[key])
  if callback then callback() end
  if persist then save() end
 end
 local function fromX(x) set(min+(max-min)*math.clamp((x-trackbar.AbsolutePosition.X)/math.max(1,trackbar.AbsoluteSize.X),0,1),true) end
 track(trackbar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;fromX(i.Position.X) end end,true)
 track(UIS.InputChanged,function(i) if drag and i.UserInputType==Enum.UserInputType.MouseMovement then fromX(i.Position.X) end end,true)
 track(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end,true)
 set(state[key],false)
end
local applyTheme
local function choice(name,desc,key,choices)
 local r=row(name,desc,54)
 local holder=corner(make("Frame",r,{
  AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-16,.5,0),
  Size=UDim2.fromOffset(#choices*88+6,39),BackgroundColor3=C.bg
 }),9)
 local function colorButtons()
  for _,b in ipairs(holder:GetChildren()) do
   if b:IsA("TextButton") then
    local on=b.Name==state[key]
    tween(b,{BackgroundColor3=on and C.white or C.card,TextColor3=on and C.bg or C.gray},.14)
   end
  end
 end
 for i,opt in ipairs(choices) do
  local b=corner(make("TextButton",holder,{
   Position=UDim2.fromOffset(4+(i-1)*88,4),Size=UDim2.fromOffset(85,31),Name=opt,
   BackgroundColor3=C.card,Text=tr(opt),TextSize=12,Font=Enum.Font.GothamBold,
   TextColor3=C.gray,AutoButtonColor=false
  }),7)
  track(b.MouseButton1Click,function()
   state[key]=opt
   if key=="Theme" and applyTheme then applyTheme() end
   colorButtons();save()
  end,true)
 end
 colorButtons()
end
local function resetState()
 for k,v in pairs(defaults) do state[k]=v end
 for k,v in pairs({Aim="R",Fly="X",Noclip="Z"}) do binds[k]=v end
 updateOverlay();refreshScale(true);save()
end
local navButtons={}
local descriptions={
 Player="Movement controls and player information",
 Visual="Overlays and player labels",
 Combat="Aim settings · precise control",
 Setting="Interface, binds and configuration"
}
local drawPage
local currentPage="Combat"
drawPage=function(page)
 currentPage=page
 clearPage()
 for _,child in ipairs(scroll:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
 pageOrder=0
 heading.Text=tr(page)
 sub.Text=tr(descriptions[page])
 scroll.CanvasPosition=Vector2.zero
 for name,b in pairs(navButtons) do
  local selected=name==page
  b.Text=({Player="♙  ",Visual="◉  ",Combat="⊕  ",Setting="⚙  "})[name]..tr(name)
  tween(b,{BackgroundColor3=selected and C.white or C.card,TextColor3=selected and C.bg or C.white},.15)
 end
 if page=="Player" then
  group("Movement modes")
  bindToggle("Fly","UI configuration · E up, Q down","Fly")
  slider("Fly Speed","Desired movement speed","FlySpeed",5,100,0)
  bindToggle("Noclip","UI configuration","Noclip")
  slider("Walk Speed","Character speed setting","WalkSpeed",8,100,0)
  slider("Jump Power","Jump strength setting","JumpPower",20,120,0)
  group("Information")
  toggle("FPS Counter","Display current frame rate","FPSCounter",updateOverlay)
 elseif page=="Visual" then
  group("ESP Control")
  local function allSwitch(on)
   for _,key in ipairs({"NameESP","UsernameESP","DistanceESP","WeaponESP","SkeletonESP","OutlineESP","BoxESP","HealthBar","PumpkinESP"}) do state[key]=on end
  end
  toggle("All ESP","Toggle visual preferences together","AllESP",allSwitch)
  toggle("Name ESP","Display name preference","NameESP")
  toggle("Username ESP","Display @username preference","UsernameESP")
  toggle("Distance ESP","Distance label preference","DistanceESP")
  toggle("Weapon ESP","Weapon name preference","WeaponESP")
  toggle("Skeleton ESP","Joint line preference","SkeletonESP")
  toggle("Outline ESP","Character outline preference","OutlineESP")
  toggle("Box ESP","Bounding frame preference","BoxESP")
  toggle("Health Bar","Health display preference","HealthBar")
  toggle("Pumpkin ESP","Seasonal objects preference","PumpkinESP")
  toggle("Team Colors","Teammates / opponents palette","TeamCheck")
  group("Display")
  slider("Text Size","Label size","TextSize",8,22,0)
  slider("Opacity","Visual opacity","EspOpacity",.2,1,2)
  slider("Max Distance","Display distance cap","MaxDistance",50,1000,0)
 elseif page=="Combat" then
  group("Aim Control")
  bindToggle("Enable Aim","UI state · no auto camera control","Aim")
  toggle("Visibility Check","Direct line-of-sight preference","VisibilityCheck")
  toggle("Team Check","Team preference shared with Visual","TeamCheck")
  toggle("Player Check","Validate character preference","PlayerCheck")
  group("Target Part")
  choice("Aim At","Target location","TargetPart",{"Head","Body","Legs"})
  group("Smoothness")
  slider("Aim Speed","0 smooth · 1 instant","AimSpeed",0,1,2)
  group("Red FOV overlay")
  toggle("Show Red FOV","Real centered red circle","FOV",updateOverlay)
  slider("FOV Radius","Circle radius in pixels","FOVRadius",40,350,0,updateOverlay)
  toggle("Crosshair","Center crosshair overlay","Crosshair",updateOverlay)
  slider("Crosshair Size","Crosshair size","CrosshairSize",4,40,0,updateOverlay)
 else
  group("Interface")
  slider("Menu Size 0–23","Compact to large","MenuSize",0,23,0,function()refreshScale(true)end)
  choice("Theme","Panel theme","Theme",{"Dark","Light"})
  choice("Language","Русский / English","Language",{"RU","EN"})
  slider("Background Opacity","Panel visibility","BackgroundOpacity",.35,1,2,function()
    main.BackgroundTransparency=1-state.BackgroundOpacity
  end)
  toggle("UI Animations","Smooth interface transitions","Animations")
  slider("Animation Speed","Transition duration","AnimationSpeed",.08,.5,2)
  toggle("Show Indicators","Colored state markers","Indicators")
  toggle("Performance Mode","Reduce cosmetic updates","PerformanceMode")
  group("Configuration")
  local reset=corner(make("TextButton",scroll,{Size=UDim2.new(1,-6,0,42),LayoutOrder=nextOrder(),
   Text=tr("RESET CONFIGURATION"),BackgroundColor3=C.card,TextColor3=C.white,TextSize=13,
   Font=Enum.Font.GothamBold,AutoButtonColor=false}),9)
  outline(reset)
  track(reset.MouseButton1Click,function()resetState();drawPage("Setting")end,true)
 end
end
applyTheme=function()
 local light=state.Theme=="Light"
 C.bg=light and Color3.fromRGB(231,233,238) or Color3.fromRGB(11,12,15)
 C.panel=light and Color3.fromRGB(244,245,249) or Color3.fromRGB(19,20,24)
 C.card=light and Color3.fromRGB(220,223,230) or Color3.fromRGB(30,31,36)
 C.hover=light and Color3.fromRGB(210,215,224) or Color3.fromRGB(42,44,51)
 C.border=light and Color3.fromRGB(170,175,187) or Color3.fromRGB(73,76,84)
 C.white=light and Color3.fromRGB(28,31,40) or Color3.fromRGB(248,248,251)
 C.gray=light and Color3.fromRGB(93,98,110) or Color3.fromRGB(158,161,170)
 main.BackgroundColor3=C.bg
 header.BackgroundColor3=C.panel
 left.BackgroundColor3=C.panel
 headTitle.TextColor3=C.white
 version.TextColor3=C.gray
 heading.TextColor3=C.white
 sub.TextColor3=C.gray
 langButton.TextColor3=C.white
 langButton.BackgroundColor3=C.card
 close.TextColor3=C.white
 close.BackgroundColor3=C.card
 cap.TextColor3=C.gray
 footer.TextColor3=C.gray
 for _,b in pairs(navButtons) do b.BackgroundColor3=C.card end
 if drawPage then drawPage(currentPage or "Combat") end
end
for i,name in ipairs({"Player","Visual","Combat","Setting"}) do
 local b=corner(make("TextButton",left,{
  Position=UDim2.fromOffset(16,55+(i-1)*64),Size=UDim2.fromOffset(186,55),
  Text=({Player="♙  Player",Visual="◉  Visual",Combat="⊕  Combat",Setting="⚙  Setting"})[name],
  TextSize=15,TextColor3=C.white,BackgroundColor3=C.card,
  AutoButtonColor=false,Font=Enum.Font.GothamBold
 }),10)
 outline(b)
 navButtons[name]=b
 track(b.MouseButton1Click,function()drawPage(name)end)
end
track(langButton.MouseButton1Click,function()
 state.Language=state.Language=="RU" and "EN" or "RU"
 langButton.Text=state.Language
 save()
 drawPage(currentPage or "Combat")
end)
local isOpen=true
local function setOpen(show)
 isOpen=show
 if show then
  main.Visible=true
  main.GroupTransparency=1
  tween(main,{GroupTransparency=0},.22)
 else
  tween(main,{GroupTransparency=1},.16)
  task.delay(.18,function()if live and not isOpen then main.Visible=false end end)
 end
end
track(close.MouseButton1Click,function()setOpen(false)end)
track(UIS.InputBegan,function(input,processed)
 if not live or UIS:GetFocusedTextBox() then return end
 if input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==Enum.KeyCode.RightShift then
  setOpen(not isOpen)
  return
 end
 if processed or not isOpen or input.UserInputType~=Enum.UserInputType.Keyboard then return end
 for key,bound in pairs(binds) do
  if input.KeyCode.Name==bound then
   state[key]=not state[key]
   save();drawPage(currentPage)
   return
  end
 end
end)
-- Drag from title bar
local dragAt=nil
local dragOriginal=nil
track(header.InputBegan,function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 then dragAt=i.Position;dragOriginal=main.Position end
end)
track(UIS.InputChanged,function(i)
 if dragAt and i.UserInputType==Enum.UserInputType.MouseMovement then
  local diff=i.Position-dragAt
  main.Position=UDim2.new(dragOriginal.X.Scale,dragOriginal.X.Offset+diff.X,
    dragOriginal.Y.Scale,dragOriginal.Y.Offset+diff.Y)
 end
end)
track(UIS.InputEnded,function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 then dragAt=nil end
end)
local fpsFrames=0
local fpsElapsed=0
track(RunService.Heartbeat,function(dt)
 if not live or not state.FPSCounter then return end
 fpsFrames=fpsFrames+1
 fpsElapsed=fpsElapsed+dt
 if fpsElapsed>=1 then
  fpsLabel.Text="FPS: "..math.floor(fpsFrames/fpsElapsed+.5)
  fpsFrames=0;fpsElapsed=0
 end
end)
local function cleanup()
 if not live then return end
 live=false
 save()
 clearPage()
 for _,c in ipairs(connections) do c:Disconnect() end
 gui:Destroy()
end
ENV.OX1DE_V5_CLEANUP=cleanup
applyTheme()
drawPage("Combat")
updateOverlay()
main.BackgroundTransparency=1-state.BackgroundOpacity
