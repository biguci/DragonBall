
local cdtimes_key = "juesai_key2"
local teamTab8 = {};
local teamwiner = {};
local teamTab8_3 = {};
local teamTab8_4 = {};

local leftLayoutTab = {}
local scaleLayoutTab = {}
local rightLayoutTab = {}
local rightLayoutTab2 = {}
local hasHandleIphoneX = false

function init()
	local rootNode = this:getLayout();
	sjzk_back = _G.CTypeCast:findButton(rootNode, "sjzk_back");
	lefttimes = _G.CTypeCast:findText(rootNode, "lefttimes"); 
	final_winner = _G.CTypeCast:findText(rootNode, "final_winner"); 

	for i=1,7 do 
		teamTab8[i] = {}
		if i<=4 then
			teamTab8[i][1] = _G.CTypeCast:findText(rootNode, "team8_1_"..i);
			teamTab8[i][2] = _G.CTypeCast:findText(rootNode, "team8_2_"..i);
		elseif i>4 and i<=6 then
			teamTab8[i][1] = _G.CTypeCast:findText(rootNode, "team4_1_"..i);
			teamTab8[i][2] = _G.CTypeCast:findText(rootNode, "team4_2_"..i);
		elseif i==7 then
			teamTab8[i][1] = _G.CTypeCast:findText(rootNode, "team2_1_"..i);
			teamTab8[i][2] = _G.CTypeCast:findText(rootNode, "team2_2_"..i);
		end	
	end 
	--[[teamwiner[1] =_G.CTypeCast:findText(rootNode, "team4_1_1");  
	teamwiner[2] =_G.CTypeCast:findText(rootNode, "team4_2_1");   
	teamwiner[3] =_G.CTypeCast:findText(rootNode, "team4_1_2");   
	teamwiner[4] =_G.CTypeCast:findText(rootNode, "team4_2_2");   
	teamwiner[5] =_G.CTypeCast:findText(rootNode, "team2_1_7");   
	teamwiner[6] =_G.CTypeCast:findText(rootNode, "team2_2_7");  ]]
	
	Image_145 = _G.CTypeCast:findImageView(rootNode,"Image_145")
	Image_145_0 = _G.CTypeCast:findImageView(rootNode,"Image_145_0")
	Image_145_1 = _G.CTypeCast:findImageView(rootNode,"Image_145_1")
	Image_145_0_1 = _G.CTypeCast:findImageView(rootNode,"Image_145_0_1")
	leftLayoutTab[1] = Image_145
	leftLayoutTab[2] = Image_145_0
	leftLayoutTab[3] = Image_145_1
	leftLayoutTab[4] = Image_145_0_1
	
	Image_145_2 = _G.CTypeCast:findImageView(rootNode,"Image_145_2")
	Image_145_0_2 = _G.CTypeCast:findImageView(rootNode,"Image_145_0_2")
	Image_145_1_0 = _G.CTypeCast:findImageView(rootNode,"Image_145_1_0")
	Image_145_0_1_0 = _G.CTypeCast:findImageView(rootNode,"Image_145_0_1_0")
	
	rightLayoutTab[1] = Image_145_0_2
	rightLayoutTab[2] = Image_145_1_0
	rightLayoutTab[3] = Image_145_0_1_0
	
	scaleLayoutTab[1] = Image_145
	scaleLayoutTab[2] = Image_145_0
	scaleLayoutTab[3] = Image_145_1
	scaleLayoutTab[4] = Image_145_0_1
	scaleLayoutTab[5] = Image_145_2
	scaleLayoutTab[6] = Image_145_0_2
	scaleLayoutTab[7] = Image_145_1_0
	scaleLayoutTab[8] = Image_145_0_1_0
	
	rightLayoutTab2[1] = Image_145_2
	
	if hasHandleIphoneX == false then
		hasHandleIphoneX = true
		_G.IphoneXHandleRight(rightLayoutTab,-180*0.2 *0.5)
		_G.IphoneXHandleRight(rightLayoutTab2,-180*0.2 * -0.34)
		_G.IphoneXHandleLeft(leftLayoutTab,180*0.2 *0.5)
		_G.IphoneXHandleScaleX(scaleLayoutTab,0.8)
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("tongWar:openFinalsSituation");
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	if (_jsonString == nil or _jsonString == "") then
		return;
	end	
	_G.print(_jsonString);
	teamName_init();
	local content = _G.cjson.decode(_jsonString)
	local step = content["step"]
	local groups = content["groups"]
	if step == "FINALS_SETTLE" then 
		lefttimes:setString(_G.TextManager():getText("tongswar_tips1"))
	elseif step == "PRELIMINARY_SETTLE" then
		lefttimes:setString(_G.TextManager():getText("tongswar_tips2"))	
	else
		local finalsEndLeftTime = content["finalsEndLeftTime"];
		_G.SuperTools():removeAllCountDown(this:getName());
		_G.SuperTools():createCountDown(finalsEndLeftTime, cdtimes_key, _G.UE_UPDATE, this:getName(), lefttimes);--倒计时
	end
	local tongId1 = groups["tongId1"]
	local tongId2 = groups["tongId2"]
	local tongName1 = groups["tongName1"]
	local tongName2 = groups["tongName2"]
	local winner = groups["winner"]
	if tongName1 ~="" then
		teamTab8[7][1]:setString(tongName1)
		deal_Text_length(teamTab8[7][1])
	end
	if tongName2 ~="" then
		teamTab8[7][2]:setString(tongName2)
		deal_Text_length(teamTab8[7][2])
	end	
	if winner ~= "-1" then
		if winner == tongId1 then
			_G.print("wrong1")
			final_winner:setString(tongName1)
		elseif 	winner == tongId2 then
			_G.print("wrong2")
			final_winner:setString(tongName2)
		end 
	end

		local left = groups["left"];
		local tongId1 = left["tongId1"]
		local tongId2 = left["tongId2"]
		local tongName1 = left["tongName1"]
		local tongName2 = left["tongName2"]
		local winner = left["winner"]
		if tongName1 ~="" then
			teamTab8[5][1]:setString(tongName1)
			deal_Text_length(teamTab8[5][1])
		end
		if tongName2 ~="" then
			teamTab8[5][2]:setString(tongName2)
			deal_Text_length(teamTab8[5][2])
		end	
		if winner ~= "-1" then
			if winner == tongId1 then
				teamTab8[7][1]:setString(tongName1)
				deal_Text_length(teamTab8[7][1])
			elseif 	winner == tongId2 then
				teamTab8[7][1]:setString(tongName2)
				deal_Text_length(teamTab8[7][1])
			end 
		end

			local left2 = left["left"];
			local tongId1 = left2["tongId1"]
			local tongId2 = left2["tongId2"]
			local tongName1 = left2["tongName1"]
			local tongName2 = left2["tongName2"]
			local winner = left2["winner"]
			if tongName1 ~="" then
				teamTab8[1][1]:setString(tongName1)
				deal_Text_length(teamTab8[1][1])
			end
			if tongName2 ~="" then
				teamTab8[2][1]:setString(tongName2)
				deal_Text_length(teamTab8[2][1])
			end	
			if winner ~= "-1" then
				if winner == tongId1 then
					teamTab8[5][1]:setString(tongName1)
					deal_Text_length(teamTab8[5][1])
				elseif 	winner == tongId2 then
					teamTab8[5][1]:setString(tongName2)
					deal_Text_length(teamTab8[5][1])
				end 
			end

			local right2 = left["right"];
			local tongId1 = right2["tongId1"]
			local tongId2 = right2["tongId2"]
			local tongName1 = right2["tongName1"]
			local tongName2 = right2["tongName2"]
			local winner = right2["winner"]
			if tongName1 ~="" then
				teamTab8[2][1]:setString(tongName1)
				deal_Text_length(teamTab8[2][1])
			end
			if tongName2 ~="" then
				teamTab8[2][2]:setString(tongName2)
				deal_Text_length(teamTab8[2][2])
			end	
			if winner ~= "-1" then
				if winner == tongId1 then
					teamTab8[5][2]:setString(tongName1)
					deal_Text_length(teamTab8[5][2])
				elseif 	winner == tongId2 then
					teamTab8[5][2]:setString(tongName2)
					deal_Text_length(teamTab8[5][2])
				end 
			end


		local right = groups["right"];
		local tongId1 = right["tongId1"]
		local tongId2 = right["tongId2"]
		local tongName1 = right["tongName1"]
		local tongName2 = right["tongName2"]
		local winner = right["winner"]
		if tongName1 ~="" then
			teamTab8[6][1]:setString(tongName1)
			deal_Text_length(teamTab8[6][1])
		end
		if tongName2 ~="" then
			teamTab8[6][2]:setString(tongName2)
			deal_Text_length(teamTab8[6][2])
		end	
		if winner ~= "-1" then
			if winner == tongId1 then
				teamTab8[7][2]:setString(tongName1)
				deal_Text_length(teamTab8[7][2])
			elseif 	winner == tongId2 then
				teamTab8[7][2]:setString(tongName2)
				deal_Text_length(teamTab8[7][2])
			end 
		end

			local left3 = right["left"];
			local tongId1 = left3["tongId1"]
			local tongId2 = left3["tongId2"]
			local tongName1 = left3["tongName1"]
			local tongName2 = left3["tongName2"]
			local winner = left3["winner"]
			if tongName1 ~="" then
				teamTab8[3][1]:setString(tongName1)
				deal_Text_length(teamTab8[3][1])
			end
			if tongName2 ~="" then
				teamTab8[3][2]:setString(tongName2)
				deal_Text_length(teamTab8[3][2])
			end	
			if winner ~= "-1" then
				if winner == tongId1 then
					teamTab8[6][1]:setString(tongName1)
					deal_Text_length(teamTab8[6][1])
				elseif 	winner == tongId2 then
					teamTab8[6][1]:setString(tongName2)
					deal_Text_length(teamTab8[6][1])
				end 
			end

			local right3 = right["right"];
			local tongId1 = right3["tongId1"]
			local tongId2 = right3["tongId2"]
			local tongName1 = right3["tongName1"]
			local tongName2 = right3["tongName2"]
			local winner = right3["winner"]
			if tongName1 ~="" then
				teamTab8[4][1]:setString(tongName1)
				deal_Text_length(teamTab8[4][1])
			end
			if tongName2 ~="" then
				teamTab8[4][2]:setString(tongName2)
				deal_Text_length(teamTab8[4][2])
			end	
			if winner ~= "-1" then
				if winner == tongId1 then
					teamTab8[6][2]:setString(tongName1)
					deal_Text_length(teamTab8[6][2])
				elseif 	winner == tongId2 then
					teamTab8[6][2]:setString(tongName2)
					deal_Text_length(teamTab8[6][2])
				end 
			end	
--[[	local lefttime = content["stepLeftTime"];
	local stepType = content["stepType"];
	if stepType == "FINALS_8_TO_4_FIGHT" then 
		match_type:setString("Vào tứ kết")
	elseif	stepType == "FINALS_4_TO_2_FIGHT" then 
		match_type:setString("Vào bán kết")
	elseif	stepType == "FINALS_2_TO_1_FIGHT" then 
		match_type:setString("Chung kết")
	end	
local records = content["records"];
	for k,v in _G.pairs(records) do 
		local stepType = v["stepType"];
		local tong1Id = v["tong1Id"]
		local tong1Name = v["tong1Name"]
		local tong2Id = v["tong2Id"]
		local tong2Name = v["tong2Name"]
		local winner = v["winner"]
		if stepType == "FINALS_8_TO_4_FIGHT" then 
			teamTab8[k][1]:setString(tong1Name)
			teamTab8[k][2]:setString(tong2Name)
			if winner == tong1Id then 
				teamwiner[k]:setString(tong1Name);
			elseif 	winner == tong2Id then 
				teamwiner[k]:setString(tong2Name);
			end	
		elseif stepType == "FINALS_4_TO_2_FIGHT" then
			teamTab8[k][1]:setString(tong1Name)
			teamTab8[k][2]:setString(tong2Name)
			if winner == tong1Id then 
				teamwiner[k]:setString(tong1Name);
			elseif 	winner == tong2Id then 
				teamwiner[k]:setString(tong2Name);
			end	
		end	

	end	

	]]--
	this:show();
end

function teamName_init( ... )
	-- body
	for i=1,7 do
		teamTab8[i][1]:setString(_G.TextManager():getText("hold"));
		teamTab8[i][2]:setString(_G.TextManager():getText("hold"));
	end	
	final_winner:setString(_G.TextManager():getText("hold"))
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "sjzk_back" then 
		_G.SuperTools():removeAllCountDown(this:getName());
		--this:hide();
		local srcUIName = this:getUserString("SrcUIName", true);

		if(srcUIName == "zhujiemian_lianmeng_zhanzheng") or (srcUIName == "zhujiemian_lianmeng_juesai") then
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);  
		else
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_lianmeng"); 
		end
	
		this:close();
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function deal_Text_length(_text)
	local length = _text:getSize().width;
	if length >= 166 then
		_text:setFontSize(20)
	end	
end	