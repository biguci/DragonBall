
local tanchukuang_layout = nil;
local no_tips_layout = nil;
local tips = nil;
local no_tips_check = nil;
local no_tips_txt = nil;
local btn_cancel_txt = nil;
local btn_ok_txt = nil;

local heroId = nil
local curType = ""  --退化 或者 重刷


function init()
	local rootNode = this:getLayout();
	
	tanchukuang_layout = _G.CTypeCast:findLayout(rootNode, "tanchukuang_layout");
	no_tips_layout = _G.CTypeCast:findLayout(rootNode, "no_tips_layout");
	tips = _G.CTypeCast:findText(rootNode, "tips");
	no_tips_txt = _G.CTypeCast:findText(rootNode, "no_tips_txt");
	btn_cancel_txt = _G.CTypeCast:findText(rootNode, "btn_cancel_txt");
	btn_ok_txt = _G.CTypeCast:findText(rootNode, "btn_ok_txt");
	no_tips_check = _G.CTypeCast:findCheckBox(rootNode, "no_tips_check");
	
	btn_ok_txt:setString(_G.TextManager():getText("queding"))
	btn_cancel_txt:setString(_G.TextManager():getText("tanchu_shezhi_bianjimingzitxtno"))
	no_tips_txt:setString(_G.TextManager():getText("denglu_check"))
	
	no_tips_check:setSelectedState(false);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		heroId = _arg0
		curType = _arg1
		initData()
		--_G.sendC2SCmd("hero:natureTip");  --不再提示状态  不用了改成当前登录不提示
		
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function initData()
	local heroProp = _G.HeroManager():getHeroFromCallMap(heroId):getProperty();
	local heroBasicProp = heroProp:getHeroData();
	
	local character_lv = heroProp:getCharacterLv()
	local character_type = heroProp:getCharacterType()
	local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
	
	local heroName = heroBasicProp.name
	local tipsTxt = ""
	
	if "chongshua" == curType then  -- 重刷
		local isShowTip = _G.SuperTools():getValue("isShowCharacterTip");
		if isShowTip == "0" or isShowTip == "" then  -- 0显示
			no_tips_layout:setVisible(true)
			no_tips_check:setSelectedState(false);
		else
			no_tips_layout:setVisible(false)
			no_tips_check:setSelectedState(true);
			chongshua()
			return
		end
		local tipsTxt1 = _G.TextManager():getText2("xinggexitong_tips29",character_data.qualityDes)
		tipsTxt = heroName..tipsTxt1
	elseif "tuihua" == curType then -- 退化
		no_tips_layout:setVisible(false)
		local tipsTxt1 = character_data.qualityDes.."Lv"..character_lv
		local tipsTxt2 = _G.TextManager():getText2("xinggexitong_tips31",tipsTxt1)
		tipsTxt = heroName..tipsTxt2
	end
	
	tips:setString(tipsTxt)
	this:show();
end

function onLoadJson(_result, _jsonString)
	_G.print("===========_jsonString:".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	local natureTip = content["natureTip"];
	if natureTip == 0 then
		no_tips_layout:setVisible(true)
		no_tips_check:setSelectedState(false);
	elseif natureTip == 1 then
		no_tips_layout:setVisible(false)
		no_tips_check:setSelectedState(true);
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_cancel" then	
		this:hide();
	elseif name == "btn_ok" then
		if "chongshua" == curType then  -- 重刷
			chongshua()
		elseif "tuihua" == curType then -- 退化
			tuihua()
		end
		this:hide();
	end
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	--_G.print("=========onTouch name:"..name);
	--_G.print("=========onTouch _type:".._type);
	if _type == "2" or _type == 2 then
		if name == "no_tips_check" then
			local state = no_tips_check:getSelectedState();
			--no_tips_check:setSelectedState(state);
			if state then
				 _G.SuperTools():setValue("isShowCharacterTip","1");
			else
				 _G.SuperTools():setValue("isShowCharacterTip","0");
			end
		end
	end
end

function chongshua()
	local state = no_tips_check:getSelectedState();
	local natureTipCmd = "hero:changeTip:0"
	if state == true then
		natureTipCmd = "hero:changeTip:1"
	elseif state == false then
		natureTipCmd = "hero:changeTip:0"
	end
	
	local item_st = _G.BagManager():getItem(8166)
	if item_st ~= nil and item_st.num > 0 then
		local text = _G.TextManager():getText("xinggexitong_tips5")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", "hero:heroNatureFlush:"..heroId..";"..natureTipCmd, "tanchukuang");
	else
		local text = _G.TextManager():getText("xinggexitong_tips4")
		_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", "hero:heroNatureFlush:"..heroId..";"..natureTipCmd, "tanchukuang");
	end
end

function tuihua()
	local msg = "hero:reduceStrength:"..heroId..":1";
	_G.sendC2SCmd(msg);
end
