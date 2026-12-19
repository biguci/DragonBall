local zhanjiItemLayout = nil;

local winId;
local faileId;

local upArrowId;
local downArrowId;

local winBgId;
local faileBgId;

local winNameBgId;
local faileNameBgId;

local rootNode
local wdh_zhanji_list

function init()
	rootNode = this:getLayout()
	wdh_zhanji_list = _G.CTypeCast:findListView(rootNode, "wdh_zhanji_list");
	
	local layer = _G.UIManager():getUIViewByName("Item_wudaohui_zhanji"):getLayout():findChildByName("wdh_zhanji_layout");
	zhanjiItemLayout = _G.CTypeCast:cast_Layout(layer);

	winId = 8122;
	faileId = 8123;

	upArrowId = 5086;
	downArrowId = 5086;

	winBgId = 10063;
	faileBgId = 10136;

	winNameBgId = 10070;	
	faileNameBgId = 10134;
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if(_ue == _G.UE_SHOW) then
		--this:show();
	elseif(_ue == _G.UE_HIDE) then
		this:hide();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "wdh_zhanji_closeBtn") then
		wdh_zhanji_list:removeAllItems();
		this:close();
	end
end

function exit()

end

function onLoadJson(_result, _jsonString)
	_G.print("=============wudaohui zhanji loadJson=============");
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);


	--战绩为空，自己伪造战绩
	-- _jsonString = "{\"lb\":[{\"rs\":1,\"sj\":100,\"name\":\"许杰涛\",\"icon\":\"7500\",\"time\":\"2016-2-24 13:00\",\"lv\":30}," .. 
	-- "{\"rs\":-1,\"sj\":0,\"name\":\"杰涛大魔王\",\"icon\":\"7501\",\"time\":\"2016-2-23 9:00\",\"lv\":40}]}";
	
	
	-- _jsonString = "{\"lb\":[{\"id\":\"3\",\"rs\":1,\"sj\":713,\"name\":\"许杰涛\",\"icon\":\"7500\",\"time\":\"2016-02-23\",\"lv\":12}," ..
	-- "{\"id\":\"3\",\"rs\":-1,\"sj\":0,\"name\":\"杰涛大魔王\",\"icon\":\"7500\",\"time\":\"2016-02-22\",\"lv\":33}]}"; --没有头像框

	wdh_zhanji_list:removeAllItems();

	local content = _G.cjson.decode(_jsonString);
	local rankArry = content["lb"];
	for i=1, #rankArry do
		local info = rankArry[i];
		local result 	= info["rs"];	--结果，1胜  0平 -1负
		local add 		= info["sj"]	--上升名次
		local name 		= info["name"]  --对手名字
		local icon 		= _G.tonumber(info["icon"]); --对手头像
		if(icon < 7000) then
			icon = 7500;
		end
		local iconKuang = _G.tonumber(info["iconFrame"]); --头像框
		if(iconKuang < 5000) then
			iconKuang = 5029;
		end
		local time 		= info["time"];	--pk时间
		local lv 		= info["lv"];	--对手等级
		local id 		= _G.tonumber(""..info["id"]);  --id

		local newLayout = zhanjiItemLayout:clone();
		wdh_zhanji_list:pushBackCustomItem(newLayout); 

		--set item ui
		local resultImg = newLayout:findChildByName("wdh_zhanji_result");	
		local txImg 	= newLayout:findChildByName("wdh_zhanji_tx");
		local txKuangImg = newLayout:findChildByName("wdh_zhanji_txKuang");	
		local lvText 	= newLayout:findChildByName("wdh_zhanji_lv");
		local nameText 	= newLayout:findChildByName("wdh_zhanji_name");
		local timeText 	= newLayout:findChildByName("wdh_zhanji_time");
		local arrowImg 	= newLayout:findChildByName("wdh_zhanji_arrow");
		local valueText = newLayout:findChildByName("wdh_zhanji_value");
		local bgImg     = newLayout:findChildByName("wdh_zhanji_bg");
		local nameBgImg = newLayout:findChildByName("wdh_zhanji_nameBg");

		resultImg = _G.CTypeCast:cast_ImageView(resultImg);
		txImg = _G.CTypeCast:cast_ImageView(txImg);
		txKuangImg = _G.CTypeCast:cast_ImageView(txKuangImg)
		lvText = _G.CTypeCast:cast_TextBMFont(lvText);
		nameText = _G.CTypeCast:cast_Text(nameText);
		timeText = _G.CTypeCast:cast_Text(timeText);
		arrowImg = _G.CTypeCast:cast_ImageView(arrowImg);
		valueText = _G.CTypeCast:cast_Text(valueText);
		bgImg = _G.CTypeCast:cast_ImageView(bgImg);
		nameBgImg = _G.CTypeCast:cast_ImageView(nameBgImg);

		txImg:loadTexture(icon);
		txKuangImg:loadTexture(iconKuang);
		lvText:setString("LV" .. lv);
		nameText:setString(name);
		timeText:setString(time);
		valueText:setString(add);

		--个别控件特殊处理
		if(result == 1) then
			resultImg:loadTexture(winId);
			arrowImg:loadTexture(upArrowId);
			bgImg:loadTexture(winBgId);
			nameBgImg:loadTexture(winNameBgId);
			valueText:setTextColor(_G.Color4B.GREEN);
		elseif(result == -1) then
			resultImg:loadTexture(faileId);
			arrowImg:loadTexture(downArrowId);
			bgImg:loadTexture(faileBgId);
			nameBgImg:loadTexture(faileNameBgId);
			valueText:setTextColor(_G.Color4B.WHITE);
		end  --没有平手
	end

	this:show();
end

