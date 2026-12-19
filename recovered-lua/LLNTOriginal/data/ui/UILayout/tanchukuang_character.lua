local curHeroId = nil
local curHeroProp = nil
local curHeroBasicProp = nil

local c_attributeDes_txt1 = nil
local c_attributeDes_Rt = nil
local character_upgrade = nil
local character_fresh = nil
local prop_tab = {}
local cur_prop_txt = nil
local next_prop_txt = nil
local no_prop1 = nil
local no_prop2 = nil
local no_prop_txt1 = nil
local no_prop_txt2 = nil
local reflush_time = nil
local fresh_txt = nil

local canReflush = false --是否可刷新

function init()
	local thisLayout = this:getLayout();
	local tck_character_title  = _G.CTypeCast:findText(thisLayout, "tck_character_title");
	fresh_txt  = _G.CTypeCast:findText(thisLayout, "fresh_txt");
	local upgrade_txt  = _G.CTypeCast:findText(thisLayout, "upgrade_txt");
	c_attributeDes_txt1  = _G.CTypeCast:findText(thisLayout, "c_attributeDes_txt1");
	c_attributeDes_Rt = _G.RichText:create(c_attributeDes_txt1);
	
	character_fresh  = _G.CTypeCast:findButton(thisLayout, "character_fresh");
	character_upgrade  = _G.CTypeCast:findButton(thisLayout, "character_upgrade");
	
	fresh_txt:setText(_G.TextManager():getText("xinggexitong_tips26"))
	tck_character_title:setText(_G.TextManager():getText("xinggexitong_tips27"))
	
	for i = 1, 4 do
		prop_tab[i] = {}
		prop_tab[i].bg = _G.CTypeCast:findImageView(thisLayout,"cur_prop"..i)
		prop_tab[i].icon = _G.CTypeCast:findImageView(thisLayout,"propIcon"..i)
		prop_tab[i].name = _G.CTypeCast:findText(thisLayout,"propName"..i)
		prop_tab[i].value = _G.CTypeCast:findText(thisLayout,"propValue"..i)
	end
	cur_prop_txt = _G.CTypeCast:findText(thisLayout,"cur_prop_txt")
	next_prop_txt = _G.CTypeCast:findText(thisLayout,"next_prop_txt")
	local xinggexitong_tips8 = _G.TextManager():getText("xinggexitong_tips8")
	local xinggexitong_tips9 = _G.TextManager():getText("xinggexitong_tips9")
	cur_prop_txt:setText(xinggexitong_tips8)
	next_prop_txt:setText(xinggexitong_tips9)
	
	no_prop1 = _G.CTypeCast:findImageView(thisLayout,"no_prop1")
	no_prop2 = _G.CTypeCast:findImageView(thisLayout,"no_prop2")
	no_prop2:setVisible(false)
	no_prop1:setVisible(false)
	no_prop_txt1 = _G.CTypeCast:findText(thisLayout,"no_prop_txt1")
	no_prop_txt2 = _G.CTypeCast:findText(thisLayout,"no_prop_txt2")
	reflush_time = _G.CTypeCast:findText(thisLayout,"reflush_time")
	show_time = _G.RichText:create(reflush_time);
	
end

function onLuaEvent(_ue, _arg0, _arg1)
	if(_ue == _G.UE_SHOW) then
		curHeroId = _arg0
		initData()
		this:show();
	elseif(_ue == _G.UE_UPDATE) then
		_G.sendC2SCmd("hero:natureTip");  --获取刷新次数
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	_G.print("===========_jsonString:".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	local flushCount = content["flushCount"]; --当天已刷新次数
	local canFlushCount = content["canFlushCount"]; --当天可刷新次数
	
	local lessFlushCount = canFlushCount - flushCount
	if flushCount < canFlushCount then
		canReflush = true
	else
		canReflush = false
	end
	
	local flushTimeTxt = _G.TextManager():getText("jingtianchongshuacishu")
	show_time:setText(flushTimeTxt.."#00FF00"..lessFlushCount.."#00FF00".."/".."#00FF00"..canFlushCount)
	
	show_time:setVisible(isHasCharacter())
	setCharacterMsg()
end

function initData()
	curHeroProp = _G.HeroManager():getHeroFromCallMap(curHeroId):getProperty();
	curHeroBasicProp = curHeroProp:getHeroData();
	_G.sendC2SCmd("hero:natureTip");  --获取刷新次数
	--setCharacterMsg()
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("name:" .. name);
	if name == "tck_character_close" then
	--_G.AudioManager():playEffect("ui/close Sound");
		this:hide()
	elseif name == "character_fresh" then
		local strengthenLv = curHeroProp:getStrengthenLv()
		if strengthenLv < _G.SYS_OPENLV_HERO_CHARACTER then
			--未开启
			local text = _G.TextManager():getText("xinggexitong_tips3")
			_G.MsgBox():addConfirmAgain2("", text, "", "");
		else
			if isHasCharacter() == false then
				local msg = "hero:initNature:"..curHeroId;
				local text = _G.TextManager():getText2("xinggexitong_tips24",curHeroBasicProp.name)
				_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", msg, "tanchukuang");
				return
			end
			
			--没刷新次数
			if canReflush == false then
				local text = _G.TextManager():getText("shiyongcishushangxian_tips")
				_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", "", "tanchukuang");
				return
			end
			
			--品质稀有以上 弹出二次确认框
			if isShowRefluchKuang() then
				_G.UIManager():FireEvent2s(_G.UE_SHOW, curHeroId, "chongshua","tanchukuang_character_reflush");
				return
			end
			
			
			local item_st = _G.BagManager():getItem(8284)
			if item_st ~= nil and item_st.num > 0 then
				local text = _G.TextManager():getText("xinggexitong_tips5")
				_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", "hero:heroNatureFlush:"..curHeroId, "tanchukuang");
			else
				local text = _G.TextManager():getText("xinggexitong_tips4")
				_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", "hero:heroNatureFlush:"..curHeroId, "tanchukuang");
			end
		end
	elseif name == "character_upgrade" then
		local strengthenLv = curHeroProp:getStrengthenLv()
		if strengthenLv < _G.SYS_OPENLV_HERO_CHARACTER then
			--未开启
			local text = _G.TextManager():getText("xinggexitong_tips3")
			_G.MsgBox():addConfirmAgain2("", text, "", "");
		else
			
			local item_st = _G.BagManager():getItem(8283)
			if item_st ~= nil and item_st.num > 0 then
				local character_lv = curHeroProp:getCharacterLv()
				local character_type = curHeroProp:getCharacterType()
				local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
				local text = _G.TextManager():getText2("xinggexitong_tips2",character_data.name)
				_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", "hero:heroNatureUpdate:"..curHeroId, "tanchukuang");
			else
				local text = _G.TextManager():getText("xinggexitong_tips1")
				_G.UIManager():FireEvent3s(_G.UE_SHOW, text, "", "shop:openUi", "tanchukuang");
			end
		end
	end
end

--当前精灵是否已经获取性格
function isHasCharacter()
	local character_lv = curHeroProp:getCharacterLv()
	local character_type = curHeroProp:getCharacterType()
	local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
	if character_data == nil then
		return false
	end
	return true
end

function setCharacterMsg()
	--重刷
	fresh_txt:setText(_G.TextManager():getText("xinggexitong_tips26"))
	local curStrengtrhenLv = curHeroProp:getStrengthenLv();
	if curStrengtrhenLv < _G.SYS_OPENLV_HERO_CHARACTER then
		--获取
		fresh_txt:setText(_G.TextManager():getText("huoqu"))
		local text1 = _G.TextManager():getText("xinggexitong_tips6")
		c_attributeDes_Rt:setText("         "..text1..":??")
		
		for i = 1, 4 do
			prop_tab[i].bg:setVisible(false)
		end
		no_prop1:setVisible(true)
		no_prop2:setVisible(true)
		no_prop_txt1:setText("??")
		no_prop_txt2:setText("??")
		character_upgrade:setVisible(false)
		character_fresh:setPositionXY(392.96,93.97)
	else
		local character_lv = curHeroProp:getCharacterLv()
		local character_type = curHeroProp:getCharacterType()
		local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
		local next_character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv + 1)
		
		if isHasCharacter() == false then
			--获取
			fresh_txt:setText(_G.TextManager():getText("huoqu"))
			local text1 = _G.TextManager():getText("xinggexitong_tips6")
			c_attributeDes_Rt:setText("         "..text1..":??")
			for i = 1, 4 do
				prop_tab[i].bg:setVisible(false)
			end
			no_prop1:setVisible(true)
			no_prop2:setVisible(true)
			no_prop_txt1:setText("??")
			no_prop_txt2:setText("??")
			character_upgrade:setVisible(false)
			character_fresh:setPositionXY(392.96,93.97)
			return
		end
		
		--[[
		for i = 1, 4 do
			prop_tab[i].bg:setVisible(true)
		end
		]]
		no_prop1:setVisible(false)
		no_prop2:setVisible(false)
		character_upgrade:setVisible(true)
		character_fresh:setPositionXY(285.32,93.97)
		local text1 = _G.TextManager():getText("xinggexitong_tips6")
		local text2 = _G.TextManager():getText("xinggexitong_tips7")
		local text3 = _G.TextManager():getText("xinggexitong_tips8")
		local text4 = _G.TextManager():getText("xinggexitong_tips9")
		
		c_attributeDes_Rt:setText(text1..":".."#FFEA3E"..character_data.name.. "Lv"..character_lv.."("..character_data.qualityDes..")")
		--设置当前属性
		local prop_msg = getCharacterPropMsg(character_data.attributeDes)
		if prop_msg == nil then
			no_prop1:setVisible(true)
			local text28 = _G.TextManager():getText("xinggexitong_tips28") 
			no_prop_txt1:setText(text28)
			for i = 1,2 do
				prop_tab[i].bg:setVisible(false)
			end
		else
			for i = 1,#prop_msg do
				prop_tab[i].bg:setVisible(true)
				prop_tab[i].name:setText(prop_msg[i].name)
				prop_tab[i].value:setText(prop_msg[i].value)
				prop_tab[i].icon:loadTexture(prop_msg[i].icon)
			end
		end
		
		if next_character_data == nil then
			no_prop2:setVisible(true)
			no_prop_txt2:setText("??")
			for i = 3,4 do
				prop_tab[i].bg:setVisible(false)
			end
		else
			no_prop2:setVisible(false)
			--设置下级属性
			local next_prop_msg = getCharacterPropMsg(next_character_data.attributeDes)
			if next_prop_msg == nil then
				no_prop2:setVisible(true)
				local text28 = _G.TextManager():getText("xinggexitong_tips28") 
				no_prop_txt2:setText(text28)
				for i = 3,4 do
					prop_tab[i].bg:setVisible(false)
				end
			else
				for i = 1,#next_prop_msg do
					local index = i + 2
					_G.print("index : "..index)
					prop_tab[index].bg:setVisible(true)
					prop_tab[index].name:setText(next_prop_msg[i].name)
					prop_tab[index].value:setText(next_prop_msg[i].value)
					prop_tab[index].icon:loadTexture(next_prop_msg[i].icon)
				end
			end
		end
	end
end

function getCharacterPropMsg(_attributeDes)
	if _attributeDes == nil or _attributeDes == "none" then
		return nil
	end
	
	local prop = {}
	local attributeDes_tab = _G.split(_attributeDes,";")
	for i = 1 ,#attributeDes_tab do
		local des_tab = _G.split(attributeDes_tab[i],":")
		prop[i] = {}
		
		local textName = des_tab[1]
		
		local xcValue = _G.tonumber((_G.string.gsub(des_tab[2],"%%","")))
		
		local sign = ""
		if xcValue > 0 then
			sign = "+"
		end
		
		if textName == "textName" or textName == "fantan" or textName == "baoji" or textName == "renxing" or textName == "shanbi" or textName == "mingzhong" or textName == "xixue" then
			prop[i].value = sign.._G.string.format("%.2f",xcValue).."%"
			--显示整数
			if textName == "fantan" or textName == "renxing" or textName == "xixue" or textName == "mingzhong" then
				prop[i].value = sign.._G.math.ceil(xcValue).."%"
			end
		else
			prop[i].value = sign.._G.string.format("%.2f",xcValue)
			--生命 攻击 能量 显示整数
			if textName == "shengming" or textName == "nengliangshangxian" or textName == "gongji" then
				prop[i].value = sign.._G.math.ceil(xcValue)
			end
		end
		
		prop[i].name = _G.TextManager():getText(textName)
		
		prop[i].icon = des_tab[3]
	end
	return prop
end

-- 重新刷新性格 是否要弹出二次确认框
function isShowRefluchKuang()
	local character_lv = curHeroProp:getCharacterLv()
	local character_type = curHeroProp:getCharacterType()
	local character_data = _G.CharacterTable():getCharacterDataByTypeAndLv(character_type,character_lv)
	
	if character_data.qualityId >= 3 then
		return true
	end
	return false
end