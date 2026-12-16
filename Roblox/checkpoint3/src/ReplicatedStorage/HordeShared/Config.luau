local C={}
C.AnimationSpeed={Normal=.75,Fast=.42,Instant=0}
C.Palette={steel=Color3.fromHex("2B3A4A"),gold=Color3.fromHex("DAA520"),snow=Color3.fromHex("E8ECEF"),wood=Color3.fromHex("5C4033"),steppe=Color3.fromHex("6B8E23"),ink=Color3.fromHex("18232F")}
C.SkirmishFactions={
 mongol={start="Sarai",units={"archer","light","infantry"}},
 cuman={start="Kipchak Camp",units={"archer","light","light"}},
 byzantine={start="Cherson",units={"heavy","spear","infantry"}},
 seljuk={start="Rayy",units={"archer","spear","light"}},
 khwarazm={start="Urgench",units={"light","spear","infantry"}},
}
C.FactionOrder={"mongol","rus","cuman","byzantine","seljuk","khwarazm"}
C.Factions={
 mongol={name="Mongol Khanate",color=Color3.fromHex("DAA520"),description="Mounted armies gain +1 movement. Steppe holdings yield extra food.",status="Playable",capital="Sarai"},
 rus={name="Rus' Principalities",color=Color3.fromHex("A52A2A"),description="Settlements gain +1 defense. Forest holdings yield extra timber.",status="AI opponent",capital="Novgorod"},
 cuman={name="Cumans / Kipchaks",color=Color3.fromHex("20B2AA"),description="Mobile light cavalry of the Wild Field.",status="Planned"},
 byzantine={name="Byzantine Empire",color=Color3.fromHex("800080"),description="Armored cataphracts and frontier defenses.",status="Planned"},
 seljuk={name="Seljuk Sultanate",color=Color3.fromHex("2B5B84"),description="Siegecraft and combined arms.",status="Planned"},
 khwarazm={name="Khwarazmshah Dynasty",color=Color3.fromHex("2E8B57"),description="Silk Road trade and royal lancers.",status="Planned"},
}
C.ResourceOrder={"gold","food","wood"}
C.Start={gold=34,food=27,wood=22}
C.UnitOrder={"archer","light","heavy","spear","infantry"}
C.Units={
 archer={name="Horse Archer",asset="Mongol_HorseArcher",hp=15,attack=7,defense=1,move=4,range=2,mounted=true,cost={gold=10,food=7}},
 light={name="Light Cavalry",asset="Mongol_LightCavalry",hp=17,attack=8,defense=2,move=4,range=1,mounted=true,cost={gold=9,food=7}},
 heavy={name="Heavy Cavalry",asset="Mongol_HeavyCavalry",hp=23,attack=10,defense=4,move=3,range=1,mounted=true,cost={gold=15,food=10,wood=3}},
 spear={name="Spearman",asset="Mongol_Spearman",hp=20,attack=7,defense=4,move=3,range=1,cost={gold=7,food=5}},
 infantry={name="Infantry",asset="Mongol_Infantry",hp=20,attack=8,defense=3,move=3,range=1,cost={gold=8,food=6}},
}
C.BuildingOrder={"farm","lumber","market","fortress"}
C.Buildings={
 farm={name="Farm",cost={wood=7,gold=3},income={food=4},terrain="food",specialty="Farming"},
 lumber={name="Timber Camp",cost={wood=5,gold=4},income={wood=4},terrain="wood",specialty="Timber"},
 market={name="Market",cost={wood=8,gold=7},income={gold=2},terrain="gold",specialty="Commerce",minLevel=2},
 fortress={name="Fortress",cost={wood=12,gold=8},defense=2},
}
C.SettlementLevels={
 {name="Village",cap=4,income={}},
 {name="Town",cap=7,population=4,buildings=1,cost={gold=10,food=12,wood=8},income={gold=2,food=1}},
 {name="City",cap=10,population=7,buildings=2,cost={gold=16,food=18,wood=12},income={gold=4,food=1,wood=1}},
}
C.TradeOrders={"buyFood","buyTimber","sellFood","sellTimber"}
C.TradeDeals={
 buyFood={name="Buy food",cost={gold=4},gain={food=2}},
 buyTimber={name="Buy timber",cost={gold=4},gain={wood=2}},
 sellFood={name="Sell food",cost={food=4},gain={gold=2}},
 sellTimber={name="Sell timber",cost={wood=4},gain={gold=2}},
}
C.SilkRoad={site="crossroads",gold=3}
C.Terrain={
 Plains={move=1,def=0,color=Color3.fromHex("91A66F"),height=.19,resource="food"},
 Steppe={move=1,def=0,color=Color3.fromHex("788D4D"),height=.26,resource="food"},
 Forest={move=2,def=1,color=Color3.fromHex("52684F"),height=.44,resource="wood"},
 Hills={move=2,def=1,color=Color3.fromHex("9A8968"),height=.61,resource="gold"},
 Mountains={move=99,def=2,color=Color3.fromHex("777C80"),height=.90},
 Water={move=99,def=0,color=Color3.fromHex("496D83"),height=.055},
 Ford={move=2,def=0,color=Color3.fromHex("709697"),height=.11},
}
C.Sizes={[12]=true,[14]=true,[16]=true}
-- Five base colors; terrain silhouettes and crossing labels carry meaning too.
C.Palette.ink=C.Palette.steel
C.Factions.mongol.color=C.Palette.gold
C.Factions.rus.color=C.Palette.snow
for name,terrain in pairs(C.Terrain) do
 terrain.color=(name=="Water" and C.Palette.steel) or
  ((name=="Forest" or name=="Hills") and C.Palette.wood) or
  (name=="Mountains" and C.Palette.snow) or
  (name=="Ford" and C.Palette.gold) or C.Palette.steppe
end
C.Terrain.Bridge={move=1,def=0,color=C.Palette.wood,height=.19}
C.FieldOrigin=Vector3.new(-260,1,-205)
C.HexRadius=4.75
C.MaxUnits=14
C.AssetScale=.76
C.ConstructionSlots={
 farm={offset=Vector3.new(-.65,0,2.9),asset="Farm",scale=.88,yaw=.12,label="South field"},
 lumber={offset=Vector3.new(.45,0,-2.95),asset="Lumber",scale=.9,yaw=-.24,label="North timber yard"},
 market={offset=Vector3.new(-2.36,0,2.87),asset="Supplies",scale=.92,yaw=.32,label="Southwest market court"},
 fortress={offset=Vector3.new(2.75,0,-1.15),asset="Palisade",scale=.52,yaw=.22,label="East gate"},
}
C.MapProfiles={
 frontier={sizes=C.Sizes,defaultSize=12,player="mongol",opponent="rus",playerCapital="sarai",
  enemyCapital="novgorod",objectives={"sarkel","crossroads","sarai"},
  rivers={amplitude=1.55,frequency=.57,fordFromNorth=2,fordFromSouth=3},
  settlements={
   {id="sarai",role="player",column=1,row="middle",terrain="Steppe"},
   {id="novgorod",role="opponent",column=-2,row="middle",terrain="Plains"},
   {id="sarkel",name="Sarkel",column=1,row="middle",fromCenter=true,terrain="Steppe"},
   {id="crossroads",name="Silk Road Ford",column=-2,row="south",fromCenter=true,terrain="Steppe"},
  }},
}
C.PrimaryMap="frontier"
local steppeUnits={archer="HorseArcher",light="LightCavalry",heavy="HeavyCavalry",spear="SpearGuard",infantry="Infantry"}
C.Civilizations={
 mongol={capital="Sarai",start={"archer","light","infantry"},units=steppeUnits,city="Ger",capitalArt="Sarai",
  fort="Palisade",perks={mountedMove=1,terrainIncome={Steppe={food=1}}}},
 rus={capital="Novgorod",start={"infantry","spear","infantry"},units={infantry="RusRetainer",spear="RusSpear"},
  recruit={"infantry","spear"},city="RusHall",capitalArt="RusHall",fort="Palisade",
  perks={cityDefense=1,terrainIncome={Forest={wood=2}}}},
 cuman={capital="Kipchak Camp",start={"archer","light","light"},units=steppeUnits,city="Hamlet",capitalArt="Hamlet",fort="Palisade"},
 byzantine={capital="Cherson",start={"heavy","spear","infantry"},units=steppeUnits,city="ByzantineKeep",capitalArt="ByzantineKeep",fort="Palisade"},
 seljuk={capital="Rayy",start={"archer","spear","light"},units=steppeUnits,city="SeljukCourt",capitalArt="SeljukCourt",fort="Palisade"},
 khwarazm={capital="Urgench",start={"heavy","infantry","light"},units=steppeUnits,city="KhwarazmCitadel",capitalArt="KhwarazmCitadel",fort="Palisade"},
}
C.Art={
 unitShape={
  archer=Vector3.new(1.06,1.17,1.10),light=Vector3.new(.98,1.08,1.13),
  heavy=Vector3.new(1.24,1.23,1.19),spear=Vector3.new(1.01,1.21,1.02),
  infantry=Vector3.new(1.20,1.08,1.15),
 },
 terrain={Plains="Meadow",Steppe="Steppe",Forest="ForestGround",Hills="HillGround",Mountains="SnowGround",
  Water="River",Ford="River",Bridge="River"},
 props={Forest={"Grove1","Grove2","Grove3"},Hills={"Hills"},Mountains={"Ridge"},Water={"Glints"},
  Ford={"Ford"},Bridge={"Bridge"}},
}
return C
