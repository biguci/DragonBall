local txttitle
local curUuid = ""

local pingceTab = {}
local heroTab = {}
local unionbg
local powerLayout
local totalzhanli 
local heroheadicon
local heroheadkuan
local btndianzan

function init()
	local rootNode = this:getLayout();
	
	powerLayout = _G.CTypeCast:findLayout(rootNode, "powerLayout");
	unionbg = _G.CTypeCast:findImageView(rootNode, "unionbg");
	txt_playername = _G.CTypeCast:findText(rootNode, "txt_playername");
	txt_lianmeng_name = _G.CTypeCast:findText(rootNode, "txt_lianmeng_name");
	txt_lianmeng_lv = _G.CTypeCast:findText(rootNode, "txt_lianmeng_lv");
	txt_viplv = _G.CTypeCast:findTextBMFont(rootNode, "txt_viplv");
	txt_zan = _G.CTypeCast:findText(rootNode, "txt_zan");
	txt_totalzan = _G.CTypeCast:findText(rootNode, "txt_totalzan");
	txt_zannum = _G.CTypeCast:findText(rootNode, "txt_zannum");
	txt_totalzannum = _G.CTypeCast:findText(rootNode, "txt_totalzannum");
	totalzhanli = _G.CTypeCast:findText(rootNode, "totalzhanli");
	heroheadkuan = _G.CTypeCast:findImageView(rootNode, "heroheadkuan");
	heroheadicon = _G.CTypeCast:findImageView(rootNode, "heroheadicon");
	btndianzan = _G.CTypeCast:findButton(rootNode, "btn_dianzan");

	for i = 1, 3 do
		pingceTab[i] = {}
		pingceTab[i].icon = _G.CTypeCast:findImageView(rootNode,"item_icon_"..i)
		pingceTab[i].basicType = _G.CTypeCast:findText(rootNode,"item_lv"..i.."_1")
		pingceTab[i].upgradeType = _G.CTypeCast:findText(rootNode,"item_lv"..i.."_2")
		pingceTab[i].basicBar = _G.CTypeCast:findLoadingBar(rootNode,"item_bar_"..i.."_1")
		pingceTab[i].upgradeBar = _G.CTypeCast:findLoadingBar(rootNode,"item_bar_"..i.."_2")
	end
	
	for i = 1, 5 do
		heroTab[i] = {}
		heroTab[i].head_kuan = _G.CTypeCast:findImageView(rootNode,"head_kuan"..i)
		heroTab[i].headpic = _G.CTypeCast:findImageView(rootNode,"headpic"..i)
		heroTab[i].headborder = _G.CTypeCast:findImageView(rootNode,"headborder"..i)
		heroTab[i].zhanli = _G.CTypeCast:findImageView(rootNode,"zhanli"..i)
		heroTab[i].txt_power = _G.CTypeCast:findText(rootNode,"txt_power"..i)
	end
	no_hero5_txt = _G.CTypeCast:findText(rootNode,"no_hero5_txt")
		no_hero5_txt:setString(_G.TextManager():getText("zanwu"));
		
	local pingce_txt1_1 = _G.CTypeCast:findText(rootNode, "pingce_txt1_1")
	local pingce_txt1_2 = _G.CTypeCast:findText(rootNode, "pingce_txt1_2")
	local pingce_txt2_1 = _G.CTypeCast:findText(rootNode, "pingce_txt2_1")
	local pingce_txt2_2 = _G.CTypeCast:findText(rootNode, "pingce_txt2_2")
	local pingce_txt3_1 = _G.CTypeCast:findText(rootNode, "pingce_txt3_1")
	local pingce_txt3_2 = _G.CTypeCast:findText(rootNode, "pingce_txt3_2")

	pingce_txt1_1:setString(_G.TextManager():getText("pingce_txt1"));
	pingce_txt1_2:setString(_G.TextManager():getText("pingce_txt2"));
	pingce_txt2_1:setString(_G.TextManager():getText("pingce_txt1"));
	pingce_txt2_2:setString(_G.TextManager():getText("pingce_txt4"));
	pingce_txt3_1:setString(_G.TextManager():getText("pingce_txt5"));
	pingce_txt3_2:setString(_G.TextManager():getText("pingce_txt6"));

	local pingce_title1 = _G.CTypeCast:findText(rootNode, "pingce_title1")
	local pingce_title2 = _G.CTypeCast:findText(rootNode, "pingce_title2")
	local pingce_title3 = _G.CTypeCast:findText(rootNode, "pingce_title3")

	pingce_title1:setString(_G.TextManager():getText("zhujiemian_pingcetxtattribute1"));
	pingce_title2:setString(_G.TextManager():getText("zhujiemian_pingcetxtattribute2"));
	pingce_title3:setString(_G.TextManager():getText("zhujiemian_pingcetxtattribute3"));

	txt_zan:setString(_G.TextManager():getText("huozan1"));
	txt_totalzan:setString(_G.TextManager():getText("zonzanshu"));

	--local tibu_title = _G.CTypeCast:findText(rootNode, "tibu_title");
	local txttitle1 = _G.CTypeCast:findText(rootNode, "txttitle1");
	local txttitle2 = _G.CTypeCast:findText(rootNode, "txttitle2");
	
	--tibu_title:setString(_G.TextManager():getText("tibuwei"));
	txttitle1:setString(_G.TextManager():getText("xinggexitong_tips32"));
	txttitle2:setString(_G.TextManager():getText("xinggexitong_tips33"));
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
		curUuid = _arg0
		_G.sendC2SCmd("friend:openFriendDetail:".._arg0);
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then
	
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("friendDetail : ".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	
	local uuid = content["uuid"]
	local lv = content["lv"]
	local gsPoint = content["gsPoint"]
	local vipLv = content["vipLv"]
	local name = content["name"]
	local tongName = content["tongName"]
	local tongLv = content["tongLv"]
	local todayLike = content["todayLike"]
	local totalLike = content["totalLike"]
	local likeState = content["likeState"]
	
	btndianzan:setEnabled(likeState == 0)

	--战力评测
	local point_hero_basic = content["point_hero_basic"]
	local point_hero_basic_type = content["point_hero_basic_type"]
	local point_hero_upgrade = content["point_hero_upgrade"]
	local point_hero_upgrade_type = content["point_hero_upgrade_type"]
	local point_hero_total_type = content["point_hero_total_type"]
	
	local jiTxt = _G.TextManager():getText("lv")
	local icon = getPingceIcon(point_hero_total_type)
	pingceTab[1].icon:loadTexture(icon)
	pingceTab[1].basicType:setString(point_hero_basic_type..jiTxt)
	pingceTab[1].upgradeType:setString(point_hero_upgrade_type..jiTxt)
	
	pingceTab[1].basicBar:setPercent(_G.tonumber(point_hero_basic) * 100)
	pingceTab[1].upgradeBar:setPercent(_G.tonumber(point_hero_upgrade) * 100)
	heroheadkuan:loadTexture(content.iconFrame)
	heroheadicon:loadTexture(content.icon)

	--装备评测
	local point_equip_basic = content["point_equip_basic"]
	local point_equip_basic_type = content["point_equip_basic_type"]
	local point_equip_upgrade = content["point_equip_upgrade"]
	local point_equip_upgrade_type = content["point_equip_upgrade_type"]
	local point_equip_total_type = content["point_equip_total_type"]
	
	icon = getPingceIcon(point_equip_total_type)
	pingceTab[2].icon:loadTexture(icon)
	pingceTab[2].basicType:setString(point_equip_basic_type..jiTxt)
	pingceTab[2].upgradeType:setString(point_equip_upgrade_type..jiTxt)
	
	pingceTab[2].basicBar:setPercent(_G.tonumber(point_equip_basic) * 100)
	pingceTab[2].upgradeBar:setPercent(_G.tonumber(point_equip_upgrade) * 100)
	
	--符文评测
	local point_rune_basic = content["point_rune_basic"]
	local point_rune_basic_type = content["point_rune_basic_type"]
	local point_rune_upgrade = content["point_rune_upgrade"]
	local point_rune_upgrade_type = content["point_rune_upgrade_type"]
	local point_rune_total_type = content["point_rune_total_type"]
	
	icon = getPingceIcon(point_rune_total_type)
	pingceTab[3].icon:loadTexture(icon)
	pingceTab[3].basicType:setString(point_rune_basic_type)
	pingceTab[3].upgradeType:setString(point_rune_upgrade_type..jiTxt)
	
	pingceTab[3].basicBar:setPercent(_G.tonumber(point_rune_basic) * 100)
	pingceTab[3].upgradeBar:setPercent(_G.tonumber(point_rune_upgrade) * 100)
	
	txt_playername:setString(name)
	txt_lianmeng_name:setString(tongName)
	txt_lianmeng_lv:setString("LV"..tongLv)
	txt_viplv:setString("VIP"..vipLv)
	txt_totalzannum:setString(totalLike)
	txt_zannum:setString(todayLike)
	totalzhanli:setString(gsPoint)

	if tongLv <= 0 then
		--没有联盟
		powerLayout:setPositionXY(30, 55);
		unionbg:setVisible(false);
	else
		powerLayout:setPositionXY(30, 75);
		unionbg:setVisible(true);
	end
	
	local heros = content["heros"]
	for i = 1,5 do
		heroTab[i].head_kuan:setVisible(false)
		heroTab[i].zhanli:setVisible(false)
	end
	if #heros < 5 then
		no_hero5_txt:setVisible(true)
	else
		no_hero5_txt:setVisible(false)
	end
	
	for i,v in _G.pairs(heros) do
		heroTab[i].head_kuan:setVisible(true)
		heroTab[i].zhanli:setVisible(true)
		
		heroTab[i].txt_power:setString(""..v.gsPoint)
		heroTab[i].head_kuan:loadTexture(_G.itemBackgroundMap[v.star])
		heroTab[i].headpic:loadTexture(v.heroPhoto)
		heroTab[i].headborder:loadTexture(_G.itemKuangMap[v.star])
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_close" then
		this:hide();
	elseif name == "btn_dianzan" then
		local msg = "friend:likeFriend:"..curUuid
		_G.sendC2SCmd(msg);
	end
end

function getPingceIcon(_Type)
	if _Type == "C" then
		return 5523
	elseif _Type == "B" then
		return 5522
	elseif _Type == "A" then
		return 5521
	elseif _Type == "S" then
		return 5518
	elseif _Type == "SS" then
		return 5519
	elseif _Type == "SSS" then
		return 5520
	end
	return 5523
end

