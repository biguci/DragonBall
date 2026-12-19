local mSelectedIndex = 0;
local mTeacherArr = {};
local mValueText = {};
local mValue = {};
local mMapBg = nil; 
local mLeftCount = 0;
local mValueGet = 0;
local mAwards = nil;
local mRefreshCost = 0;
local mMaxRmb = 0;
local mXiulianValue = 0;
local mRewardJson;

local rootNode
local room_refreshCost
local room_leftCount
local room_xiulianValue
local xiulian_bg
local xiulian_eff

function init()
	rootNode = this:getLayout();

	mTeacherArr[1] =  _G.CTypeCast:findImageView(rootNode,"teacher1");  
	mTeacherArr[2] =  _G.CTypeCast:findImageView(rootNode,"teacher2");
	mTeacherArr[3] =  _G.CTypeCast:findImageView(rootNode,"teacher3");
	mTeacherArr[4] =  _G.CTypeCast:findImageView(rootNode,"teacher4");
	mTeacherArr[5] =  _G.CTypeCast:findImageView(rootNode,"teacher5");

	mValueText[1] =  _G.CTypeCast:findText(rootNode,"room_xiulianValue1");
	mValueText[2] =  _G.CTypeCast:findText(rootNode,"room_xiulianValue2");
	mValueText[3] =  _G.CTypeCast:findText(rootNode,"room_xiulianValue3");
	mValueText[4] =  _G.CTypeCast:findText(rootNode,"room_xiulianValue4");
	mValueText[5] =  _G.CTypeCast:findText(rootNode,"room_xiulianValue5");

	xiulian_eff =  _G.CTypeCast:findLayout(rootNode,"xiulian_eff");
	xiulian_eff:setEnabled(false);

	room_refreshCost = _G.CTypeCast:findTextBMFont(rootNode, "room_refreshCost");
	room_leftCount = _G.CTypeCast:findText(rootNode, "room_leftCount");
	room_xiulianValue = _G.CTypeCast:findText(rootNode, "room_xiulianValue");
	xiulian_bg = _G.CTypeCast:findImageView(rootNode, "xiulian_bg");

	cur_xiulianValue_txt = _G.CTypeCast:findText(rootNode, "cur_xiulianValue_txt");
	give_free_txt = _G.CTypeCast:findText(rootNode, "give_free_txt");
	left_count_txt = _G.CTypeCast:findText(rootNode, "left_count_txt");
	xiulian_change_txt = _G.CTypeCast:findText(rootNode, "xiulian_change_txt");
	teach_autochange_txt  =  _G.CTypeCast:findText(rootNode, "teach_autochange_txt");

	cur_xiulianValue_txt:setString(_G.TextManager():getText("cur_xiulianValue"))
	give_free_txt:setString(_G.TextManager():getText("give_free"))
	left_count_txt:setString(_G.TextManager():getText("left_count"))
	xiulian_change_txt:setString(_G.TextManager():getText("xiulian_change"))
	teach_autochange_txt:setString(_G.TextManager():getText("xiulian_autochange"))

end


function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		local msg = "hero:openXiuLianRoomUI";
		_G.sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
	elseif _ue == _G.UE_UPDATE then

	end

end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then return end
	_G.print("===zjm_xiulian_room:====");
	_G.print("this is jsonString:" .. _jsonString);

	local content =  _G.cjson.decode(_jsonString);

	local xiulianType = content["type"]; --0打开主界面  --1普通刷新  --2一键刷新  --3修炼后
	mSelectedIndex = content["nowTeacher"];  --0开始
	mRefreshCost = content["resetRmb"];
	mLeftCount = content["remainUse"];
	local totalCount = content["maxUse"];
	mXiulianValue = content["nowPoint"];
	local bgId = content["bj"];
	local teachers = content["teachers"];
	mAwards = content["reward"];  --要重新拼，不用这个，用mRewardJson
	mMaxRmb = content["maxRmb"];
	mRewardJson = _jsonString;   --把整个json塞给通用奖励框，解析其中奖励部分

	if(xiulianType == 0) then
		--no effect
	elseif(xiulianType == 1) then
		--_G.SuperTools():playUiEffectNode(40068, xiulian_eff, this:getName());
	elseif(xiulianType == 2) then
		--_G.SuperTools():playUiEffectNode(40068, xiulian_eff, this:getName());
	elseif(xiulianType == 3) then
		--特效在上行cmd之前播放
	end

	if bgId ~= nil then
		if mMapBg ~= nil then 	--已经添加背景图，判断id是否相同，不同直接替换就好了
			local mapid = mMapBg:getMapId();
			if(mapid ~= bgId) then
				mMapBg:setMapId(bgId);
			end
		else
			local mapbg = _G.CMapLayer:createMap(bgId);
			if mapbg ~= nil then
				mMapBg = mapbg;
				xiulian_bg:addChild(mapbg, 1);
			end
		end
	end

	for i=1,#mTeacherArr do
		if(i == mSelectedIndex + 1) then
		-- 	mTeacherArr[i]:loadTextureNormal(10374);  	--使用button控件，但是实际上不需要点击，改成img好了
		-- 	mTeacherArr[i]:restoreLastContentSize();
		-- 	mTeacherArr[i]:setEnabled(true);	
			mTeacherArr[i]:loadTexture(10374);
		else
			-- mTeacherArr[i]:loadTextureNormal(10366);
			-- mTeacherArr[i]:restoreLastContentSize();
			-- mTeacherArr[i]:setEnabled(false);
			mTeacherArr[i]:loadTexture(10366);
		end
	end

	room_refreshCost:setString(mRefreshCost);
	room_leftCount:setString(mLeftCount .. "/" .. totalCount);
	room_xiulianValue:setString(mXiulianValue);

	for k, v in _G.pairs(teachers) do 
		local exp = v["value"];
		local teacherId = v["tId"];
		mValueText[k]:setString(_G.TextManager():getText2("get_xiulianValue",exp));
		mValue[k] = exp;
	end

 	if(this:isShow() == false) then
		this:show();
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if(name == "btn_back") then
		_G.UIManager():FireEvent1f(_G.UE_UPDATE_DATA, mXiulianValue, "bianqiang_xiulian");
		removeMap();
		this:close();
	elseif(name == "btn_help") then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "xiulian_room", "tanchu_zuiqiangwangzhe_guizeshuoming");
	elseif(name == "room_refresh") then	
		local rmb = _G.UserManager():getRmb();
		if(mSelectedIndex == 4) then 
			local content = _G.TextManager():getText("tutorLvMax");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		elseif(mLeftCount == 0) then
			local content = _G.TextManager():getText("cannotrefresh");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		elseif(rmb < mRefreshCost) then  --交给服务器，懒得处理
			-- local content = "钻石不够！";
			-- _G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			-- return;
		end

		local msg = "hero:resetTeacher";
		_G.sendC2SCmd(msg);
	elseif(name == "room_xiulian") then
		mValueGet = mValue[mSelectedIndex+1];  --s索引从0开始，c索引从1开始，所以+1
		if(mLeftCount ==0) then
			local content = _G.TextManager():getText("nonums");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end

		xiulian_eff:setEnabled(true);
		_G.SuperTools():playUiEffectNode(40077, xiulian_eff, this:getName());  --修改成图片渐变特效
		_G.MyTimer():registerAgent("xiulian_reward", "room_xiulian_func_reward", this:getName(), 2.0, 1, false);
		_G.MyTimer():registerAgent("xiulian_value", "room_xiulian_func_value", this:getName(), 2.4, 1, false);
	elseif(name == "room_oneKeyRefresh") then
		local rmb = _G.UserManager():getRmb();
		if(mSelectedIndex == 4) then 
			local content = _G.TextManager():getText("tutorLvMax");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		elseif(mLeftCount == 0) then
			local content =  _G.TextManager():getText("cannotrefresh");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		elseif(rmb < mMaxRmb) then
			local content = _G.TextManager():getText("noRmb");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return;
		end

		local msg = "hero:oneKeyResetTeacher";
		_G.sendC2SCmd(msg);
	elseif(name == "room_box") then
		_G.print("===yulan baoxiang===");
		--local rewards = 
		_G.UIManager():FireEvent1s1f(_G.UE_SHOW, mRewardJson, 1, "tanchukuang_tongyongjiangli");
	elseif(name == "room_addTimes") then
		_G.sendC2SCmd("hero:buyTrainCount:0");
	end
end

function room_xiulian_func_reward()
	_G.SuperTools():removeUIEffect(this:getName());  --不是循环特效，不用手动删除,定时可能早于特效，所以手动移除吧
	_G.MyTimer():unregisterAgent("xiulian_reward", this:getName());

	--修炼
	local msg = "hero:heroTeach";
	_G.sendC2SCmd(msg); 
end

function room_xiulian_func_value()
	_G.MyTimer():unregisterAgent("xiulian_value", this:getName());
	xiulian_eff:setEnabled(false);

	--获得修炼值tips
	local content = _G.TextManager():getText2("getValue",mValueGet);  --点击修炼时设置好
	_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
end

function removeMap()
	-- body
	if(mMapBg ~= nil) then
		mMapBg:removeFromParent();
		mMapBg = nil;
	end
end

function exit()
	removeMap();
end
