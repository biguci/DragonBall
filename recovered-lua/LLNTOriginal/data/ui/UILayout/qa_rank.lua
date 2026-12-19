local rankList
local rankItem

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_qa_rank"):getLayout():findChildByName("itemLayout");
	rankItem = _G.CTypeCast:cast_Layout(layer);

	rankList = _G.CTypeCast:findListView(rootNode, "rank_list");
	local Text_name = _G.CTypeCast:findText(rootNode, "Text_name")
	local Text_num = _G.CTypeCast:findText(rootNode, "Text_num")
	local Text_time = _G.CTypeCast:findText(rootNode, "Text_time")
	local rankTip = _G.CTypeCast:findText(rootNode, "rankTip")

	Text_name:setString(_G.TextManager():getText("role_name"))
	Text_num:setString(_G.TextManager():getText("qa_rightnum"))
	Text_time:setString(_G.TextManager():getText("qa_longtime"))
	rankTip:setString(_G.TextManager():getText("qa_tips"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("answer:openRankUi");
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == nil then
		return;
	end
	_G.print("---qa rank:  ".._jsonString);
	local content = _G.cjson.decode(_jsonString);
	initData(content)
end

function initData(data)
	rankList:removeAllItems();
	rankList:jumpToTop();

	for k,v in _G.pairs(data.taskInfoList) do
		local newLayout = rankItem:clone();
		rankList:pushBackCustomItem(newLayout);

		local txt_rank = _G.CTypeCast:findText(newLayout, "txt_rank");
		local txt_name = _G.CTypeCast:findText(newLayout, "txt_name");
		local txt_num = _G.CTypeCast:findText(newLayout, "txt_num");
		local txt_time = _G.CTypeCast:findText(newLayout, "txt_time");

		local time2 = _G.math.floor(v.time/1000)
		local hour, minute, second = _G.timeFormat(time2)
		
		txt_rank:setString(v.rank)
		txt_name:setString(v.name)
		txt_num:setString(v.trueNum)
		txt_time:setString(hour..":"..minute..":"..second)
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_close" then
		this:hide()
	end
end
