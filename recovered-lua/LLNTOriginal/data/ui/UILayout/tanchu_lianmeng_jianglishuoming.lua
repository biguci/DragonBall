


function init()
	local rootNode = this:getLayout(); 
	rewards_tips_back = _G.CTypeCast:findButton(rootNode, "rewards_tips_back");
	rewards_tips_txt = _G.CTypeCast:findText(rootNode, "rewards_tips_txt"); 
	rewards_list = _G.CTypeCast:findScrollView(rootNode, "rewards_list"); 
	tipsRichText = _G.RichText:create(rewards_tips_txt);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		if _arg0 == "final" then
			tipsRichText:setString(_G.TextManager():getText("final_award"));
		elseif _arg0 == "preliminary" then 
			tipsRichText:setString(_G.TextManager():getText("preliminary_award"));
		end	
		rewards_list:setInnerContainerSize(tipsRichText:getContentSize());
		_G.print("height = ".. tipsRichText:getContentSize().height .. " " .. rewards_list:getInnerContainerSize().height);
		if (tipsRichText:getContentSize().height < rewards_list:getInnerContainerSize().height) then 
			rewards_tips_txt:setPositionXY(0, rewards_list:getInnerContainerSize().height - tipsRichText:getContentSize().height);
		else
			rewards_tips_txt:setPositionXY(0, 0);
		end
		rewards_list:scrollToTop(0, false);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "rewards_tips_back" then
		this:hide();
	end

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

