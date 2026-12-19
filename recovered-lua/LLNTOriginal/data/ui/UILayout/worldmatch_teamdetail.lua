local rootNode

local teamWidgetData = {}
local diImg = {}
local resultImg = {}

function init()
	rootNode = this:getLayout();

	diImg = {"10063", "10136"} --红，蓝
	resultImg = {"8122", "8123"} --胜，负

	for i=1,3 do
		teamWidgetData[i] = {}
		teamWidgetData[i].teamresult = _G.CTypeCast:findImageView(rootNode, "teamresult"..i);
		teamWidgetData[i].teambg = _G.CTypeCast:findImageView(rootNode, "teambg"..i);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_arg0 = _G.tonumber(_arg0)
		this:show();
		_G.sendC2SCmd("championships:pkLogDetail:".._arg0)
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("teamdetail jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);
	initData(content.logsDetail)
end

function initData(data)

	for k,v in _G.pairs(data) do
		if v.result == -1 then  --lost
			teamWidgetData[k].teamresult:loadTexture(resultImg[2])
			teamWidgetData[k].teambg:loadTexture(diImg[2])
		elseif v.result == 1 then 
			teamWidgetData[k].teamresult:loadTexture(resultImg[1])
			teamWidgetData[k].teambg:loadTexture(diImg[1])
		elseif v.result == 0 then 
			teamWidgetData[k].teambg:setVisible(false)
		end
		
		for k2,v2 in _G.pairs(v.heros) do
			
			local pos = v2.position
			local teamdi = _G.CTypeCast:findImageView(rootNode, "teamdi"..k.."_"..pos);
			local teamicon = _G.CTypeCast:findImageView(rootNode, "teamicon"..k.."_"..pos);
			local teamkuan = _G.CTypeCast:findImageView(rootNode, "teamkuan"..k.."_"..pos);
			local teamlv = _G.CTypeCast:findTextBMFont(rootNode, "teamlv"..k.."_"..pos);

			teamlv:setString("LV"..v2.lv)
			local heroId = _G.tonumber(v2.hero)
			local starLv = v2.star
			if heroId > 0 then
				
				local iconId = _G.HeroTable():getItemById(heroId).photoId;
				local bgIcon = _G.getPinjieBackground(starLv);
				local kuangIcon = _G.getPinjieColor(starLv);

				teamdi:loadTexture(bgIcon)
				teamkuan:loadTexture(kuangIcon)
				teamicon:loadTexture(iconId)
				teamicon:setVisible(true)
				teamlv:setVisible(true)
			else
				teamicon:setVisible(false)
				teamlv:setVisible(false)
				teamdi:loadTexture("5249")
				teamkuan:loadTexture("5256")
			end
		end
	end
	
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "closeBtn" then
		this:hide()
	end
end
