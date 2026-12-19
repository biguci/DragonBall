local Scroll

function init()
	local rootNode = this:getLayout();
	Scroll = _G.CTypeCast:findScrollView(rootNode, "Scroll");
	wdh_reward_txt = _G.CTypeCast:findText(rootNode, "wdh_reward_txt");
	rewardRichText = _G.RichText:create(wdh_reward_txt);
	
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		local textKey = "wdh_reward_preview"
		if _arg0 ~= nil then
			textKey = _arg0
		end		
		rewardRichText:setString(_G.TextManager():getText(textKey));
		Scroll:setInnerContainerSize(rewardRichText:getContentSize());
		_G.print("height = ".. rewardRichText:getContentSize().height .. " " .. Scroll:getInnerContainerSize().height);
		if (rewardRichText:getContentSize().height < Scroll:getInnerContainerSize().height) then 
			wdh_reward_txt:setPositionXY(0, Scroll:getInnerContainerSize().height - rewardRichText:getContentSize().height);
		else
			wdh_reward_txt:setPositionXY(0, 0);
		end
		Scroll:scrollToTop(0, false);
	elseif _ue == _G.UE_HIDE then
		this:hide();	
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "nandu_close" then 
		this:close();
	end 	
end

function exit()

end