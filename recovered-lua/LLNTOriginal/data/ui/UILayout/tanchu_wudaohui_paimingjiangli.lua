local wdh_topRankNum = nil;
local wdh_rankNum = nil;
local wdh_upNum = nil;
local wdh_reward = nil;

function init()
	local rootNode = this:getLayout();
	wdh_topRankNum = _G.CTypeCast:findText(rootNode, "wdh_topRankNum");
	wdh_rankNum = _G.CTypeCast:findText(rootNode, "wdh_rankNum");
	wdh_upNum = _G.CTypeCast:findText(rootNode, "wdh_upNum");
	wdh_reward = _G.CTypeCast:findTextBMFont(rootNode, "wdh_reward");

	wdh_maxrank_txt = _G.CTypeCast:findText(rootNode, "wdh_maxrank_txt");
	wdh_currank_txt = _G.CTypeCast:findText(rootNode, "wdh_currank_txt");
	wdh_award_txt = _G.CTypeCast:findText(rootNode, "wdh_award_txt");
	onclick_tips = _G.CTypeCast:findText(rootNode, "onclick_tips");

	wdh_maxrank_txt:setString(_G.TextManager():getText("wdh_maxrank"))
	wdh_currank_txt:setString(_G.TextManager():getText("wdh_currank"))
	wdh_award_txt:setString(_G.TextManager():getText("wdh_award"))
	onclick_tips:setString(_G.TextManager():getText("onclick_tips"))


end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
	
	elseif _ue == _G.UE_HIDE then
		this:close();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("---paimingjiangli loadJson---");
	if(_jsonString == nil) then
		return;
	end

	if(_G.Common:isEmpty(_jsonString) == true) then
		return;
	end

	_G.print("jsonString:" .. _jsonString);

	local content = _G.cjson.decode(_jsonString);
	if(content["pvpTopRank"] == nil) then
		--_G.battle_jiesuan_dealByType(true);
		return;
	end
	
	local pvpTopRank = content["pvpTopRank"]; -- 最高等级
	local pvpRank = content["pvpRank"];
	local pvpRankDis = content["pvpRankDis"];
	local rewardRmb = content["rewardRmb"];

	wdh_topRankNum:setString(pvpTopRank);
	wdh_rankNum:setString(pvpRank);
	wdh_upNum:setString(pvpRankDis);
	wdh_reward:setString(rewardRmb);

	this:show();
end


function onClick(_sender)
	local name = _sender:getName();
	if(name == "wdh_rank") then
		this:close();
	end
end
