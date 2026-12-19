local zhanjiItemLayout = nil;

local winId;
local faileId;

local winBgId;
local faileBgId;

local winNameBgId;
local faileNameBgId;

local zqzs_zhanji_list

function init()
	local rootNode = this:getLayout();
	zqzs_zhanji_list = _G.CTypeCast:findListView(rootNode, "zqzs_zhanji_list");

	local layer = _G.UIManager():getUIViewByName("Item_zuiqiangzhanshi_zhanji"):getLayout():findChildByName("zqzs_zhanji_layout");
	zhanjiItemLayout = _G.CTypeCast:cast_Layout(layer);

	winId = 8122;
	faileId = 8123;
	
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
	if(name == "zqzs_zhanji_closeBtn") then
		zqzs_zhanji_list:removeAllItems();
		this:close();
	end
end

function exit()

end

function onLoadJson(_result, _jsonString)
	_G.print("=============zuiqiangzhanshi zhanji loadJson=============");
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);


	--战绩为空，自己伪造战绩
	-- _jsonString = "{\"logs\":[{\"isWin\":0,\"targetName\":\"许杰涛\",\"targetLv\":48,\"targetHead\":\"7500\",\"targetHeadFrame\":\"5029\",\"time\":\"02/24 19:11\",\"changePoint\":10}," ..
	-- "{\"isWin\":1,\"targetName\":\"杰涛大魔王\",\"targetLv\":67,\"targetHead\":\"7501\",\"targetHeadFrame\":\"5029\",\"time\":\"02/24 19:11\",\"changePoint\":40}]}" 

	
	zqzs_zhanji_list:removeAllItems();

	local content = _G.cjson.decode(_jsonString);
	local rankArry = content["logs"];
	for i=1, #rankArry do
		local info = rankArry[i];
		local result 	= info["isWin"];	--结果，1胜  0负
		local name 		= info["targetName"]  --对手名字
		local lv 		= info["targetLv"];	--对手等级
		local touxiang 	= _G.tonumber(info["targetHead"]); --对手头像
		if(touxiang < 7000) then
			touxiang = 7500;
		end
		local touxiangkuang = _G.tonumber(info["targetHeadFrame"]); --头像框
		if(touxiangkuang < 5000) then
			touxiangkuang = 5029;
		end
		local time 		= info["time"];	--pk时间
		local winPoint = info["changePoint"]; --胜点

		local newLayout = zhanjiItemLayout:clone();
		zqzs_zhanji_list:pushBackCustomItem(newLayout); 

		--set item ui
		local resultImg = newLayout:findChildByName("zqzs_zhanji_result");
		local nameText 	= newLayout:findChildByName("zqzs_zhanji_name");
		local lvText 	= newLayout:findChildByName("zqzs_zhanji_lv");	
		local txImg 	= newLayout:findChildByName("zqzs_zhanji_tx");
		local txKuangImg = newLayout:findChildByName("zqzs_zhanji_txKuang");	
		local timeText 	= newLayout:findChildByName("zqzs_zhanji_time");
		local winPointText = newLayout:findChildByName("zqzs_zhanji_winPoint");
		local bgImg     = newLayout:findChildByName("zqzs_zhanji_bg");
		local nameBgImg = newLayout:findChildByName("zqzs_zhanji_nameBg");

		resultImg = _G.CTypeCast:cast_ImageView(resultImg);
		nameText = _G.CTypeCast:cast_Text(nameText);
		lvText = _G.CTypeCast:cast_TextBMFont(lvText);
		txImg = _G.CTypeCast:cast_ImageView(txImg);
		txKuangImg = _G.CTypeCast:cast_ImageView(txKuangImg);
		timeText = _G.CTypeCast:cast_Text(timeText);
		winPointText = _G.CTypeCast:cast_Text(winPointText);
		bgImg = _G.CTypeCast:cast_ImageView(bgImg);
		nameBgImg = _G.CTypeCast:cast_ImageView(nameBgImg);

		nameText:setString(name);
		lvText:setString(lv);
		txImg:loadTexture(touxiang);
		txKuangImg:loadTexture(touxiangkuang)		
		timeText:setString(time);

		--个别控件特殊处理
		if(result == 1) then
			resultImg:loadTexture(winId);
			bgImg:loadTexture(winBgId);
			nameBgImg:loadTexture(winNameBgId);

			winPointText:setString("+" .. winPoint);
			winPointText:setTextColor(_G.Color4B.GREEN);
		elseif(result == 0) then
			resultImg:loadTexture(faileId);
			bgImg:loadTexture(faileBgId);
			nameBgImg:loadTexture(faileNameBgId);

			winPointText:setString(winPoint);
			winPointText:setTextColor(_G.Color4B.RED);
		end

	end

	this:show();
end

