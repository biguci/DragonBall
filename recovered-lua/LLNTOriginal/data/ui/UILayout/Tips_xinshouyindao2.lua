

local defaultX = 0;
local defaultY = 0;
local guideId;
local richText = nil;
function init()
	local thisLayout = this:getLayout();
	
	textPanel = _G.CTypeCast:findLayout(thisLayout, "textPanel");
	btn_skip = _G.CTypeCast:findButton(thisLayout, "btn_skip");
	heroText = _G.CTypeCast:findText(thisLayout, "heroText");
	heroSpine = _G.CTypeCast:findImageView(thisLayout, "heroSpine");
	
	local textPanelPos = textPanel:getPosition();
	defaultX = textPanelPos.x;
	defaultY = textPanelPos.y;
	
	btn_skip:setVisible(true);	-- mo lai nut bo qua
	
	if richText == nil then
		richText = _G.RichText:create(heroText);
	end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		guideId = _arg0;
		updateData();
	elseif _ue == _G.UE_HIDE then
		closeUI();
	elseif _ue == _G.UE_UPDATE then
		
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("=====onClick guide _sender name:"..name);
	if name == "mask" then
		closeUI();
	elseif name == "btn_event" then	
		_G.GuideManager():callTarget("onClick");
		closeUI();
	elseif name == "btn_skip" then
		_G.GuideManager():closeGuide();
		closeUI();
	end
	
end

function onTouch(_sender, _type)
	local name = _sender:getName();
	_G.print("=====onTouch guide _sender name:"..name);
	--0 begin  1 move  2 end  3 cancel
	if name == "btn_event" then	
		_G.GuideManager():callTarget("onTouch");
		closeUI();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function updateData()
	
	local data = _G.GuideUiTable():getItemById(guideId);
	if data.noticeStr == "" then
		--无文字说明
		textPanel:setVisible(false);
	else
		--有文字说明
		textPanel:setVisible(true);
	end
	
	local X = defaultX;
	local Y = defaultY;
	if data.x == 0 and data.y == 0 then

	else
		X = data.x;
		Y = data.y;
	end
--	_G.print("==============defaultX:"..defaultX.."   defaultY:"..defaultY.."  X:"..X.."  Y:"..Y);
	heroSpine:loadTexture(data.imageId);
	local str = "";
	if data.headName ~= "" then
		str = data.headName..":\" "..data.noticeStr.." \"";
	else
		str = data.noticeStr;
	end
	textPanel:setPositionXY(X, Y);
	richText:setString(str);
	_G.print(">>>>>>>>>>>>>>>>>>>>>>   guide tips:"..str);
end

function closeUI()
	--设置引导状态为false
	_G.GuideManager():setGuiding(false);
	this:hide();
	
	--如果结束了,就发一条消息刷新guanqia_page
	if _G.GuideManager():isFinishAllGuide() == true then
		_G.UIManager():FireEvent1s(_G.UE_UPDATE, "FinishGuild_UpdateTips", "guanqia_xuanguan");
	end
end