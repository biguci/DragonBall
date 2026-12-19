
local gonggaoRichText;
local gonggao_txt = nil;
local gonggao_ok_Btn = nil;
local gonggao_Scroll = nil;

function init()
	local rootNode = this:getLayout();
	gonggao_ok_Btn = _G.CTypeCast:findButton(rootNode, "gonggao_ok_Btn");
	gonggao_Scroll = _G.CTypeCast:findScrollView(rootNode, "gonggao_Scroll");
	gonggao_txt = _G.CTypeCast:findText(gonggao_Scroll, "gonggao_txt");
	gonggaoRichText = _G.RichText:create(gonggao_txt);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		if _G.ConfigManager():getResType() == 1 then --ios正版屏蔽
			return;
		end

		if _arg0 == 0 then
			local ret = _G.GuideManager():isFinishAllGuide();
			if ret == false then
				this:close();
				return;
			end	
			this:show();
			local announce = _G.ProtocolManager():getAnnounce2();
			_G.print("announce:..........."..announce);
			gonggaoRichText:setString(announce);
			gonggao_Scroll:setInnerContainerSize(gonggaoRichText:getContentSize());
			_G.print("height = ".. gonggaoRichText:getContentSize().height .. " " .. gonggao_Scroll:getInnerContainerSize().height);
			if (gonggaoRichText:getContentSize().height < gonggao_Scroll:getInnerContainerSize().height) then 
				gonggao_txt:setPositionXY(0, gonggao_Scroll:getInnerContainerSize().height - gonggaoRichText:getContentSize().height);
			else
				gonggao_txt:setPositionXY(0, 0);
			end
			gonggao_Scroll:scrollToTop(0, false);
		elseif 	_arg0 == 1 then
			local ret = _G.GuideManager():isFinishAllGuide();
			if ret == false then
				this:close();
				return;
			end	
			_G.sendC2SCmd("pop:open:1")
			
			this:close();
		end	


	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	if(_G.Common:isEmpty(_jsonString)) then
		return;
	end
	if _G.GuideManager():isFinishAllGuide() == false then
		return;	-- acc moi dang trong huong dan: khong chen bang thong bao
	end
	local content = _G.cjson.decode(_jsonString);
	local announce = content["content"];
	if announce == nil or announce == "" then
		return;
	end
	this:show();
	gonggaoRichText:setString(announce);
	gonggao_Scroll:setInnerContainerSize(gonggaoRichText:getContentSize());
	if (gonggaoRichText:getContentSize().height < gonggao_Scroll:getInnerContainerSize().height) then
		gonggao_txt:setPositionXY(0, gonggao_Scroll:getInnerContainerSize().height - gonggaoRichText:getContentSize().height);
	else
		gonggao_txt:setPositionXY(0, 0);
	end
	gonggao_Scroll:scrollToTop(0, false);
end

function onClick(_sender)
	local name = _sender:getName();
	
	if name == "gonggao_ok_Btn" then
		_G.sendC2SCmd("pop:open:1")
		this:close();
	end

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end