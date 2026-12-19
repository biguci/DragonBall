local recordItemLayout = nil;

local bgTB = {}
local resultTB = {};

local recordList;
local uuid

function init()
	local rootNode = this:getLayout();
	recordList = _G.CTypeCast:findListView(rootNode, "record_list");

	local layer = _G.UIManager():getUIViewByName("Item_worldmatch_record"):getLayout():findChildByName("itemLayout");
	recordItemLayout = _G.CTypeCast:cast_Layout(layer);

	--胜，负
	bgTB = {"10063", "10136"} 
	resultTB = {"8122", "8123"}  
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		_G.sendC2SCmd("championships:pkLog")
		uuid = _arg0
		this:show();
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "btnClose") then
		_G.UIManager():FireEvent1f(_G.UE_UPDATE, 2, "worldmatch_main");
		recordList:removeAllItems();
		this:close();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	local content = _G.cjson.decode(_jsonString);
	if #content.logs < 1 then return end

	_G.print("fight record  jsonString: " .. _jsonString);
	initData(content.logs)
end

function initData(data)
	recordList:removeAllItems();
	for k,v in _G.pairs(data) do
		local newLayout = recordItemLayout:clone();
		recordList:pushBackCustomItem(newLayout); 

		local bgImg = _G.CTypeCast:findImageView(newLayout, "bgImg");	--win
		local result = _G.CTypeCast:findImageView(newLayout, "result");
		local headKuang = _G.CTypeCast:findImageView(newLayout, "headKuang");
		local head = _G.CTypeCast:findImageView(newLayout, "head");
		local headlv = _G.CTypeCast:findTextBMFont(newLayout, "headLv");
		local nameBg = _G.CTypeCast:findImageView(newLayout, "nameBg");
		local headname = _G.CTypeCast:findText(newLayout, "headname");
		local time = _G.CTypeCast:findText(newLayout, "time");
		local ranknum = _G.CTypeCast:findText(newLayout, "ranknum");
		local ranknochange = _G.CTypeCast:findText(newLayout, "ranknochange");
		local serverbg = _G.CTypeCast:findImageView(newLayout, "serverbg");
		local server = _G.CTypeCast:findText(newLayout, "server");
		local chenghao = _G.CTypeCast:findText(newLayout, "chenghao");
		local arrow_up = _G.CTypeCast:findImageView(newLayout, "arrow_up");
		local arrow_down = _G.CTypeCast:findImageView(newLayout, "arrow_down");
		local lookBtn = _G.CTypeCast:findButton(newLayout, "lookBtn");
		local txtlook = _G.CTypeCast:findText(newLayout, "txtlook");
		txtlook:setString(_G.TextManager():getText("jbs11"))
		lookBtn:setUserString("index", v.index)
		if v.isWin == 0 then  --无结果

		elseif v.isWin == -1 then  --失败
			result:loadTexture(resultTB[2])
			bgImg:loadTexture(bgTB[2])
		elseif v.isWin == 1 then  --胜利
			result:loadTexture(resultTB[1])
			bgImg:loadTexture(bgTB[1])
		end
		arrow_up:setVisible(v.rankChange > 0)
		arrow_down:setVisible(v.rankChange < 0)
		headKuang:loadTexture(v.targetIconFrame)
		head:loadTexture(v.targetIcon)
		headlv:setString(v.targetLv)
		headname:setString(v.targetName)
		chenghao:setString(v.danName)
		time:setString(v.time)
		ranknochange:setString(_G.TextManager():getText("worldmatch_rank_noChange"))
		ranknochange:setVisible(v.rankChange == 0)
		ranknum:setVisible(v.rankChange ~= 0)
		ranknum:setString(v.rankChange)
		server:setString(v.serverName)
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)					--邮件点击事件
	local name = _touchSender:getName();
	_G.print("fight record  name:", name);
	if (name == "lookBtn") then
		local index = _touchSender:getUserString("index")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, index, "worldmatch_teamdetail");
	end
end