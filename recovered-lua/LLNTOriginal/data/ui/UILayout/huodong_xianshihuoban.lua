local star_ball = {};
local skill_list = {};
local Timer1 = "key1";
local Timer2 = "key2";
local skillDataList = {};
local star; 
function init()
	local rootNode = this:getLayout(); 
	local layer = _G.UIManager():getUIViewByName("Item_xianshihuoban_jiangli"):getLayout():findChildByName("itemLayout");
	jianliItemLayout = _G.CTypeCast:cast_Layout(layer);

	my_rank_txt = _G.CTypeCast:findText(rootNode, "my_rank_txt");
	my_score_txt = _G.CTypeCast:findText(rootNode, "my_score_txt");
	xshb_xiangqing_Btn = _G.CTypeCast:findButton(rootNode, "xshb_xiangqing_Btn");
	xshb_rank_Btn = _G.CTypeCast:findButton(rootNode, "xshb_rank_Btn");
	jssgw_back_main = _G.CTypeCast:findButton(rootNode, "jssgw_back_main");
	hero_kuang = _G.CTypeCast:findImageView(rootNode, "hero_kuang");
	hero_icon = _G.CTypeCast:findImageView(rootNode, "hero_icon");
	lefttime_tips_txt = _G.CTypeCast:findText(rootNode, "lefttime_tips_txt");
	left_time_txt = _G.CTypeCast:findText(rootNode, "left_time_txt");
	recruit_panel = _G.CTypeCast:findImageView(rootNode, "recruit_panel");
	free_time_img = _G.CTypeCast:findImageView(rootNode, "free_time_img");
	free_time_txt = _G.CTypeCast:findText(rootNode, "free_time_txt");
	diamondOne_txt = _G.CTypeCast:findText(rootNode, "diamondOne_txt");
	recruitOne_Btn = _G.CTypeCast:findButton(rootNode, "recruitOne_Btn");
	recruitTen_Btn = _G.CTypeCast:findButton(rootNode, "recruitTen_Btn");
	diamondTen_txt = _G.CTypeCast:findText(rootNode, "diamondTen_txt");
	xshb_spine = _G.CTypeCast:findLayout(rootNode, "xshb_spine");

	star_ball[1] = _G.CTypeCast:findImageView(rootNode, "star_ball1");
	star_ball[2] = _G.CTypeCast:findImageView(rootNode, "star_ball2");
	star_ball[3] = _G.CTypeCast:findImageView(rootNode, "star_ball3");
	star_ball[4] = _G.CTypeCast:findImageView(rootNode, "star_ball4");
	star_ball[5] = _G.CTypeCast:findImageView(rootNode, "star_ball5");

	skill_list[0] = _G.CTypeCast:findButton(rootNode, "hero_skill1");
	skill_list[1] = _G.CTypeCast:findButton(rootNode, "hero_skill2");
	skill_list[2] = _G.CTypeCast:findButton(rootNode, "hero_skill3");
	skill_list[3] = _G.CTypeCast:findButton(rootNode, "hero_skill4");
	skill_list[4] = _G.CTypeCast:findButton(rootNode, "hero_skill5");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		_G.CPacketManager:sendC2SCmd("activity:limitedpartner:openui");
		_G.SuperTools():removeAllCountDown(this:getName());
	elseif _ue == _G.UE_HIDE then
		_G.SuperTools():removeAllCountDown(this:getName());
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	
	_G.print(_jsonString)
	local content = _G.cjson.decode(_jsonString);
	local uitype = _G.tonumber(content["t"])
	if uitype ~= nil then 
		if uitype == 6 then 
			tanchukuang_xianshi_huoban_init(_jsonString)
		end	
	else
		uitype = _G.tonumber(content["type"])
		if uitype == 6 or uitype == 7 or uitype == 8 then
			_G.CPacketManager:sendC2SCmd("activity:limitedpartner:openui");
		end	
	end	
end

function tanchukuang_xianshi_huoban_init( _jsonString )
	_G.SuperTools():removeAllCountDown(this:getName());
	local content = _G.cjson.decode(_jsonString);
	local diamondOne = content["rmb1cost"]
    local diamondTen = content["rmb10cost"]
    star = _G.tonumber(content["star"])
    local heroId = _G.tonumber(content["heroId"])
    local myRank = _G.tonumber(content["myrank"]) 
    local mySorce = _G.tonumber(content["myscore"]) 
    local firstRmb10 = _G.tonumber(content["firstRmb10"]) -- 是否首次10抽
    leftTime = _G.tonumber(content["leftTime"]) 
    local itemTab = content["items"]
    local callTimes = _G.tonumber(content["callTime"]) 
    local freeCD = _G.tonumber(content["freeCD"])

    local heroData = _G.HeroTable():getItemById(heroId);
    local photoId = heroData.photoId;
    _G.print("photoId........"..photoId)
	local animationId = heroData.animationId;            -- 英雄spine id
	_G.print("heroId.......:"..heroId.."star...............:"..star)
	local controlHero = _G.HeroManager():getDisplayHero(10002,star);
	local heroSt = controlHero:getProperty();
	local size = heroSt:getSkillVecSize();
	_G.print("size======================"..size)
	local count = 0;
	local tempTable = {};
		for i = 0, size - 1 do
			local skillData = heroSt:getSkillInfo(i);
			local skill = _G.SkillTable():getItemById(skillData.mSkillId);
			if skill.icon > 0 then
				if count <= #skill_list then
					skill_list[count]:loadTextureNormal(skill.icon);
					skill_list[count]:loadTexturePressed(skill.icon);
					tempTable[count] = skillData.mSkillId;
					count = count + 1;
				end
			end
		end
		if count > 0 then
			skillDataList = tempTable;
		end

	hero_icon:loadTexture("7500");
	
	_G.SuperTools():displaySpine(xshb_spine, ""..animationId, "idle", 1.0);
	for i = 1,star do 
		star_ball[i]:setVisible(true);
	end

	--[[local controlHero =	_G.HeroManager():getDisplayHero(10001,star)
	local heroData = controlHero:getProperty()
	local size = heroData:getSkillVecSize();
	_G.print("size================"..size)
	for i = 0,size-1 do
		local skillData = heroData:getSkillInfo(i);
		local skill = _G.SkillTable():getItemById(skillData.mSkillId);
		_G.print("skill.icon..."..skill.icon)
		skill_list[i+1]:loadTexture(""..skill.icon)
	end	
]]
	my_rank_txt:setString(myRank)
	my_score_txt:setString(mySorce)
	diamondOne_txt:setString(diamondOne)
	diamondTen_txt:setString(diamondTen)


	if leftTime > 0 then 
		_G.SuperTools():createCountDown(leftTime, Timer1, _G.UE_UPDATE, this:getName(), left_time_txt);--剩余时间倒计时
	else	
		left_time_txt:setVisible(false)
		lefttime_tips_txt:setString(_G.TextManager():getText("over"))
		recruit_panel:setVisible(false)
	end

	if freeCD > 0 then 	
		free_time_txt:setVisible(true);
		_G.SuperTools():createCountDown(freeCD, Timer2, _G.UE_UPDATE, this:getName(), free_time_txt);--免费倒计时
	else
		free_time_txt:setVisible(false);
		diamondOne_txt:setString(_G.TextManager():getText("free_call"));
		free_time_img:setVisible(false);
	end	
	xshb_reward_list:removeAllItems();
	
	_G.print("itemTab.......".._G.table.maxn(itemTab))
	for k,v in _G.pairs(itemTab) do 
		local itemData = "";
		local newLayout = jianliItemLayout:clone();
		xshb_reward_list:pushBackCustomItem(newLayout);
		xshb_jianli_txt = _G.CTypeCast:findText(newLayout, "xshb_jianli_txt");
		suitAttributeRichText = _G.RichText:create(xshb_jianli_txt);
		local rank = v["paiming"]
		itemData = itemData.._G.TextManager():getText2("rank",rank)
		local itemTab = v["item"]

		for a,b in _G.pairs(itemTab) do 
			local itemId = b["id"]
			local count = b["count"]

			local name = ""
			if itemId then
				local itemBase = _G.ItemTable():getItemById(itemId);
				name = itemBase.name
			else
				local heroId = b["hero"]
				local start = b["start"]
				local heroData = _G.HeroTable():getItemById(heroId)
				_G.print("heroId........"..heroId)
				local heroName = heroData.name
				name = start.._G.TextManager():getText("star")..heroName
			end
			itemData = itemData.."#08D73A"..name.."#ffffff".."*"..count
			if a < _G.table.maxn(itemTab) then
				itemData = itemData..","
			else
				itemData = itemData..";"
			end		 
		end
		suitAttributeRichText:setString(itemData)	
		--xshb_jianli_txt:setString(itemData)	
	end	
	xshb_reward_list:jumpToTop();

end	


function onClick(_sender)
	local name = _sender:getName();
	if name == "jssgw_back_main" then 
		_G.SuperTools():removeAllSpine(xshb_spine);
		_G.SuperTools():removeAllCountDown(this:getName());
		this:hide();
		_G.UIManager():FireEvent(_G.UE_REAPOINT_UPDATE, "yingxiong_xiangqing");
	elseif name == "recruitOne_Btn" then 
		if 	leftTime <= 0 then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("over"), "", "", "tanchukuang");
		    return;
		end	
		_G.CPacketManager:sendC2SCmd("activity:limitedpartner:rmb1");
		_G.CPacketManager:sendC2SCmd("activity:limitedpartner:openui");
	
		_G.SuperTools():removeAllCountDown(this:getName());
	elseif name == "recruitTen_Btn" then 
		if 	leftTime <= 0 then 
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("over"), "", "", "tanchukuang");
		    return;
		end	
				_G.CPacketManager:sendC2SCmd("activity:limitedpartner:rmb10");
		_G.CPacketManager:sendC2SCmd("activity:limitedpartner:openui");	
	elseif name == "xshb_rank_Btn" then 
		_G.UIManager():FireEvent(_G.UE_SHOW,"tanchu_huodong_xianshihuoban_jifenpaiming")
	elseif name == "xshb_xiangqing_Btn" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW,"xianshihuoban","tanchu_zuiqiangwangzhe_guizeshuoming")
	elseif name == "btn_back" then
		this:hide();	
	elseif name == "hero_skill1" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, skillDataList[0], "Tips_jineng");
	elseif name == "hero_skill2" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, skillDataList[1], "Tips_jineng");
	elseif name == "hero_skill3" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, skillDataList[2], "Tips_jineng");
	elseif name == "hero_skill4" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, skillDataList[3], "Tips_jineng");
	elseif name == "hero_skill5" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, skillDataList[4], "Tips_jineng");
	elseif name == "hero_icon" then
		_G.UIManager():FireEvent2f(_G.UE_SHOW, 10002,star,"tanchu_tips");
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end