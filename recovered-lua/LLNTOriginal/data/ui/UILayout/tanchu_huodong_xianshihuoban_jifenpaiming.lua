


function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_xianshihuoban_jifenpaiming"):getLayout():findChildByName("itemLayout");
	paimingItemLayout = _G.CTypeCast:cast_Layout(layer);
	xshb_paiming_score = _G.CTypeCast:findText(rootNode, "xshb_paiming_score"); 
	xshb_paiming_rank = _G.CTypeCast:findText(rootNode, "xshb_paiming_rank");
	btn_back = _G.CTypeCast:findButton(rootNode, "btn_back"); 

	cur_rank_txt = _G.CTypeCast:findText(rootNode, "cur_rank_txt");
	role_name_txt = _G.CTypeCast:findText(rootNode, "role_name_txt");
	maxstar_txt = _G.CTypeCast:findText(rootNode, "maxstar_txt");

	cur_rank_txt:setString(_G.TextManager():getText("cur_rank"))
	role_name_txt:setString(_G.TextManager():getText("role_name"))
	maxstar_txt:setString(_G.TextManager():getText("maxstar"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.CPacketManager:sendC2SCmd("activity:limitedpartner:showRank");

	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	this:show();
	_G.print(_jsonString);

	local content = _G.cjson.decode(_jsonString);
 	local rankTab = content["rank"]
 	local myRank = _G.tonumber(content["myRank"])
 	local myScore = _G.tonumber(content["myScore"])

 	if myRank <= 0 then
    	myRank = "Chưa lên bảng"
    end

	xshb_paiming_rank:setString(myRank)
	xshb_paiming_score:setString(myScore)

	xshb_paiming_list:removeAllItems(); -- 清除数据
 	for k,v in _G.pairs(rankTab) do
 		local newLayout = paimingItemLayout:clone();
		xshb_paiming_list:pushBackCustomItem(newLayout);
		paiming_item_rank = _G.CTypeCast:findText(newLayout, "paiming_item_rank");
		paiming_item_score = _G.CTypeCast:findText(newLayout, "paiming_item_score");
		paiming_item_name = _G.CTypeCast:findText(newLayout, "paiming_item_name");

 		local rank = v["paiming"]
 		local name = v["name"]
 		local score = v["score"]
		
		paiming_item_rank:setString(rank)
		paiming_item_score:setString(score)
		paiming_item_name:setString(name)

 	end
	

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_back" then 
		this:hide();
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end