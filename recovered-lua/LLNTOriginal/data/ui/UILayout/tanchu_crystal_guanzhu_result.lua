local use_old_btn_txt = nil
local skill_old_txt = nil
local oldName = nil
local oldJobIcon = nil
local oldIcon = nil
local oldShuxingTab = {}
local oldLv = nil
local old_remark = nil
local oldStarTab = {}
local old_skill_tips = {}

local use_new_btn_txt = nil
local skill_new_txt = nil
local newName = nil
local newJobIcon = nil
local newIcon = nil
local newShuxingTab = {}
local newLv = nil
local new_remark = nil
local newStarTab = {}
local new_skill_tips = {}

local order_tips = nil

local bagId = ""  --灌注纯晶的背包id
local oldItemId = 0 --灌注纯晶的物品id
local newItemId = 0 --新纯晶的物品id
local crystalLv = 0 --纯晶等级
local oldOrder = 0
local newOrder = 0

local mAction = nil
local thisLayout = nil
function init()
	thisLayout = this:getLayout();
	
	use_old_btn_txt = _G.CTypeCast:findText(thisLayout, "use_old_btn_txt");
	skill_old_txt = _G.CTypeCast:findText(thisLayout, "skill_old_txt");
	oldName = _G.CTypeCast:findText(thisLayout, "oldName");
	oldJobIcon = _G.CTypeCast:findImageView(thisLayout, "oldJobIcon");
	oldIcon = _G.CTypeCast:findImageView(thisLayout, "oldIcon");
	
	for i = 1, 3 do
		oldShuxingTab[i] = {}
		oldShuxingTab[i].layout = _G.CTypeCast:findLayout(thisLayout, "shuxing_layout_old"..i);
		oldShuxingTab[i].name = _G.CTypeCast:findText(thisLayout, "shuxing_name_old"..i);
		oldShuxingTab[i].value = _G.CTypeCast:findText(thisLayout, "shuxing_value_old"..i);
	end
	
	use_new_btn_txt = _G.CTypeCast:findText(thisLayout, "use_new_btn_txt");
	skill_new_txt = _G.CTypeCast:findText(thisLayout, "skill_new_txt");
	newName = _G.CTypeCast:findText(thisLayout, "newName");
	newJobIcon = _G.CTypeCast:findImageView(thisLayout, "newJobIcon");
	newIcon = _G.CTypeCast:findImageView(thisLayout, "newIcon");
	
	for i = 1, 3 do
		newShuxingTab[i] = {}
		newShuxingTab[i].layout = _G.CTypeCast:findLayout(thisLayout, "shuxing_layout_new"..i);
		newShuxingTab[i].name = _G.CTypeCast:findText(thisLayout, "shuxing_name_new"..i);
		newShuxingTab[i].value = _G.CTypeCast:findText(thisLayout, "shuxing_value_new"..i);
	end
	
	newLv = _G.CTypeCast:findText(thisLayout, "newLv");
	new_remark = _G.CTypeCast:findText(thisLayout, "new_remark");
	for i = 1,7 do
		newStarTab[i] = _G.CTypeCast:findImageView(thisLayout, "newStarIcon"..i);
	end
	new_skill_tips = _G.CTypeCast:findText(thisLayout, "new_skill_tips");
	
	oldLv = _G.CTypeCast:findText(thisLayout, "oldLv");
	old_remark = _G.CTypeCast:findText(thisLayout, "old_remark");
	for i = 1,7 do
		oldStarTab[i] = _G.CTypeCast:findImageView(thisLayout, "oldStarIcon"..i);
	end
	old_skill_tips = _G.CTypeCast:findText(thisLayout, "old_skill_tips");
	
	order_tips = _G.CTypeCast:findText(thisLayout, "order_tips");
	
	use_old_btn_txt:setString(_G.TextManager():getText("crystal_guanzhu_tck_btn1"))
	use_new_btn_txt:setString(_G.TextManager():getText("crystal_guanzhu_tck_btn2"))
	old_skill_tips:setString(_G.TextManager():getText("crystal_guanzhu_tck_skillTips"))
	new_skill_tips:setString(_G.TextManager():getText("crystal_guanzhu_tck_skillTips"))
	
	local action = this:getActionTimeline();
	mAction = action:clone();
	thisLayout:runAction(mAction)
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:close()
	elseif _ue == _G.UE_UPDATE then   --
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("guanzhu_result : ".._jsonString)
	local content = _G.cjson.decode(_jsonString);
	
	bagId = content["bagId"]
	oldItemId = content["itemId"]
	newItemId = content["newItemId"]
	crystalLv = content["lv"]
	
	initData()
	this:show()
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("name : "..name)
	if name == "use_old_btn" then
		this:close()
	elseif name == "use_new_btn" then
		--crystal:useNewCrystal:旧的纯晶背包ID:新的纯晶物品ID
		local cmdStr = "crystal:useNewCrystal:"..bagId..":"..newItemId
		--_G.sendC2SCmd(cmdStr)
		--this:hide()
		local content = _G.TextManager():getText("crystal_use_up")
		if oldOrder > newOrder then
			content = _G.TextManager():getText("crystal_use_down")
		end
		
		_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", cmdStr, "tanchukuang");
		
	end
end

function initData()
	setOldMsg()
	setNewMsg()
	
	mAction:play("float", true);
	
	local order_tips_txt = _G.TextManager():getText("crystal_order_equal")
	if oldOrder > newOrder then
		order_tips_txt = _G.TextManager():getText("crystal_order_down")
	elseif oldOrder < newOrder then
		order_tips_txt = _G.TextManager():getText("crystal_order_up")
	end
	order_tips:setString(order_tips_txt)
end

function setOldMsg()
	local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(oldItemId,crystalLv)
	local skillId = crystalLvData:getSkillByIndex(0)
	local skill = _G.SkillTable():getItemById(skillId);
	local remark = skill.remark
	local attributeStr = crystalLvData.attributeStr
	local attributeTab = _G.split(attributeStr,";");
	
	for i = 1, 3 do
		oldShuxingTab[i].layout:setVisible(false)
	end
	
	for i = 1,#attributeTab do
		oldShuxingTab[i].layout:setVisible(true)
		local txtName,value = _G.attribute_str_parse(attributeTab[i])
		oldShuxingTab[i].name:setString(txtName)
		oldShuxingTab[i].value:setString("+"..value)
	end
	skill_old_txt:setString(remark)
	
	local itemBase = _G.ItemTable():getItemById(oldItemId)
	
	local photoId = itemBase.photoId
	local name = itemBase.name
	local startLv = itemBase.startLv
	oldOrder = itemBase.crystalOrder
	local crystalAttributeType = itemBase.crystalAttributeType;
	local jobIconId = 5299
	if crystalAttributeType == 0 then  --物理
		jobIconId = 5300
	elseif crystalAttributeType == 1 then --魔法
		jobIconId = 5300
	end
	oldIcon:loadTexture(photoId)
	oldJobIcon:loadTexture(jobIconId)
	oldName:setString(name)
	oldLv:setString("lv"..crystalLv)
	old_remark:setString(itemBase.useRemark)
	
	for i = 1,7 do
		if i <= startLv then
			oldStarTab[i]:loadTexture("5005")
		else
			oldStarTab[i]:loadTexture("5006")
		end
	end
end

function setNewMsg()
	local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(newItemId,crystalLv)
	local skillId = crystalLvData:getSkillByIndex(0)
	local skill = _G.SkillTable():getItemById(skillId);
	local remark = skill.remark
	local attributeStr = crystalLvData.attributeStr
	local attributeTab = _G.split(attributeStr,";");
	
	for i = 1, 3 do
		newShuxingTab[i].layout:setVisible(false)
	end
	
	for i = 1,#attributeTab do
		newShuxingTab[i].layout:setVisible(true)
		local txtName,value = _G.attribute_str_parse(attributeTab[i])
		newShuxingTab[i].name:setString(txtName)
		newShuxingTab[i].value:setString("+"..value)
	end
	skill_new_txt:setString(remark)
	
	local itemBase = _G.ItemTable():getItemById(newItemId)
	newOrder = itemBase.crystalOrder
	local photoId = itemBase.photoId
	local name = itemBase.name
	local startLv = itemBase.startLv
	local crystalAttributeType = itemBase.crystalAttributeType;
	local jobIconId = 5299
	if crystalAttributeType == 0 then  --物理
		jobIconId = 5300
	elseif crystalAttributeType == 1 then --魔法
		jobIconId = 5300
	end
	newIcon:loadTexture(photoId)
	newJobIcon:loadTexture(jobIconId)
	newName:setString(name)
	newLv:setString("lv"..crystalLv)
	new_remark:setString(itemBase.useRemark)
	
	for i = 1,7 do
		if i <= startLv then
			newStarTab[i]:loadTexture("5005")
		else
			newStarTab[i]:loadTexture("5006")
		end
	end
end
