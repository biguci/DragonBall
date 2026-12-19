local eventType = nil;
local cloneWidget = nil;
local iconPanel = nil;
local iconPanelName;
local uiName;
local photoId;
local action;
local hpValue;
local notice_str;
local notice_x;
local notice_y;

function init()
	local thisLayout = this:getLayout();
	mainPanel = _G.CTypeCast:findLayout(thisLayout, "mainPanel");
	bgPanel = _G.CTypeCast:findLayout(thisLayout, "bgPanel");
	mask = _G.CTypeCast:findImageView(thisLayout, "mask");
	notice_panel = _G.CTypeCast:findLayout(thisLayout, "notice_panel");
	hero_spine = _G.CTypeCast:findImageView(thisLayout, "hero_spine");
	notice_text = _G.CTypeCast:findText(thisLayout, "notice_text");
	
	skip_btn = _G.CTypeCast:findButton(thisLayout, "skip_btn");
	click_widget_panel = _G.CTypeCast:findLayout(thisLayout, "click_widget_panel");
	zdjm_head_icon_panel = _G.CTypeCast:findLayout(thisLayout, "zdjm_head_icon_panel");
	head_icon_panel = _G.CTypeCast:findLayout(thisLayout, "head_icon_panel");
	head_icon_imagebg = _G.CTypeCast:findImageView(thisLayout, "head_icon_imagebg");
	head_icon_image = _G.CTypeCast:findImageView(thisLayout, "head_icon_image");
	
	mp_hp_panel = _G.CTypeCast:findLayout(thisLayout, "mp_hp_panel");
	head_hp_loadingBar = _G.CTypeCast:findLoadingBar(thisLayout, "head_hp_loadingBar");
	head_mp_loadingBar = _G.CTypeCast:findLoadingBar(thisLayout, "head_mp_loadingBar");
	head_icon_action = _G.CTypeCast:findImageView(thisLayout, "head_icon_action");
	effect_hand = _G.CTypeCast:findLayout(thisLayout, "effect_hand");
	effect_circle = _G.CTypeCast:findLayout(thisLayout, "effect_circle");
	
	action = this:getActionTimeline():clone();
	zdjm_head_icon_panel:runAction(action);

	cloneWidget = nil;
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3, _arg4, _arg5)

	if _ue == _G.UE_SHOW then
		local mType = _arg0;
		if  mType == "xinshouzhandou_dazhao" then 
			eventType = _arg1;         --事件类型 
			iconPanelName = _arg2;   --大招头像控件名
			uiName = _arg3;      --控件所在脚本名
			photoId = _arg4;
			hpValue = _arg5;
			
			if eventType == "first_fight" or eventType == "guanka_fight" then 
				notice_panel:setVisible(false);
				effect_circle:setVisible(false);
				skip_btn:setVisible(false);
				mask:setVisible(true);
				click_widget_panel:setVisible(true);
				zdjm_head_icon_panel:setVisible(true);

				if _G.GameMachine():isPauseFight() == false then _G.GameMachine():switchPauseFight(); end
				show_dazhao_effect();
				
				this:show();
			else
				hide_deal();
				--_G.UIManager():FireEvent(_G.UE_HIDE, this:getName());
			end
			
		elseif mType == "xinshouyindao_showTips" then 
			if this:isShow() == false then 
				this:show();
			end
			
			notice_str = _arg1;
			notice_x = _G.tonumber(_arg2);
			notice_y = _G.tonumber(_arg3);
			
			notice_panel:setVisible(true);
			mask:setVisible(false);
			skip_btn:setVisible(false);
			click_widget_panel:setVisible(false);
			
			set_notice();
		elseif mType == "xinshouyindao_servant" then 
			iconPanelName = _arg1;   --大招头像控件名
			uiName = _arg2;      	 --控件所在脚本名
			notice_str = _arg3;
			notice_x = _G.tonumber(_arg4);
			notice_y = _G.tonumber(_arg5);

			notice_panel:setVisible(true);
			mask:setVisible(true);
			skip_btn:setVisible(false);
			click_widget_panel:setVisible(true);
			zdjm_head_icon_panel:setVisible(false)

			if _G.GameMachine():isPauseFight() == false then _G.GameMachine():switchPauseFight(); end
			show_servant_effect();

			this:show();
		end
		
		
	elseif _ue == _G.UE_HIDE then
		_G.print("---real hide");
		hide_deal();

	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end
end

function hide_deal()
	if cloneWidget ~= nil then 
		cloneWidget:removeFromParent();
--		cloneWidget:release();
		cloneWidget = nil;
	end
	if action ~= nil and action:isPlaying() == true then
		action:gotoFrameAndPause(0);
	end
	_G.SuperTools():removeWidgetEffect(effect_hand);
	_G.SuperTools():removeWidgetEffect(effect_circle);
	this:close();
end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("sender name  "..name .. " " ..iconPanelName);
	
	if name == "zdjm_head_icon_panel" then--点击大招
		if eventType == "first_fight" then 
			if _G.GameMachine():isPauseFight() == true then _G.GameMachine():switchPauseFight(); end
			_G.UIManager():FireEvent1s(_G.UE_SHOW, "xinshouyindao_skill_delay", "Tips_xinshouyindao");
			_G.GuideSystemManager():clickCloneButton(iconPanel, uiName);
		elseif eventType == "guanka_fight" then 
			if _G.GameMachine():isPauseFight() == true then _G.GameMachine():switchPauseFight(); end
			_G.GuideSystemManager():clickCloneButton(iconPanel, uiName);		
		end
		--重新显示原来界面的控件
		iconPanel:setVisible(true);
		hide_deal();

	elseif name == iconPanelName then 
		if _G.GameMachine():isPauseFight() == true then _G.GameMachine():switchPauseFight(); end
		_G.GuideSystemManager():clickCloneButton(iconPanel, uiName);	
		--重新显示原来界面的控件
		iconPanel:setVisible(true);
		hide_deal();
	end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end

function show_dazhao_effect()
	
	local uiView = _G.UIManager():getUIViewByName(uiName);
	local rootNode = uiView:getLayout();
	if rootNode == nil then 
		_G.print("-------Can't find "..uiName..". Open UI error");
		return;
	end
	--获取点击的头像控件 
	iconPanel = _G.CTypeCast:findWidget(rootNode, iconPanelName);
	local pos = iconPanel:getWorldPosition();
	local anchorPoint = iconPanel:getAnchorPoint();
	click_widget_panel:setAnchorPoint(anchorPoint);
	effect_hand:setAnchorPoint(anchorPoint);

	click_widget_panel:setPosition(pos);
	effect_hand:setPosition(pos);
	iconPanel:setVisible(false);
		
	head_icon_image:loadTexture(photoId);
	if action ~= nil and action:isPlaying() == false then
		action:play("head_animation", true);
	end
	head_hp_loadingBar:setPercent(hpValue);
	
	_G.SuperTools():removeWidgetEffect(effect_hand);
	_G.SuperTools():playUiEffectNode(40067, effect_hand);
	
	-- if cloneWidget ~= nil then 
		-- cloneWidget:removeFromParent();
		-- cloneWidget:release();
		-- cloneWidget = nil;
	-- end
	
	--将头像控件复制到当前界面
	-- cloneWidget = iconPanel:clone();
	-- click_widget_panel:addChild(cloneWidget);
	-- cloneWidget:setPositionXY(0, 0);
	
	-- 复制头像的action
	-- local action = uiView:getActionTimeline();
	-- local headAction = action:clone();
	
	-- this:setActionTimeline(headAction);
	-- cloneWidget:runAction(headAction);
	
	-- if headAction~=nil and headAction:isPlaying() == false then
		-- headAction:play("head_animation", true);
	-- end
end

function set_notice()
	notice_panel:setPositionXY(notice_x, notice_y);
	notice_text:setText(notice_str);
end

function show_servant_effect()
	set_notice();

	local uiView = _G.UIManager():getUIViewByName(uiName);
	local rootNode = uiView:getLayout();
	if rootNode == nil then 
		_G.print("-------Can't find "..uiName..". Open UI error");
		return;
	end

	--获取点击的控件 
	iconPanel = _G.CTypeCast:findWidget(rootNode, iconPanelName);
	local pos = iconPanel:getWorldPosition();
	local anchorPoint = iconPanel:getAnchorPoint();
	click_widget_panel:setContentSize(iconPanel:getContentSize());
	click_widget_panel:setAnchorPoint(anchorPoint);
	effect_hand:setAnchorPoint(anchorPoint);
	effect_circle:setAnchorPoint(anchorPoint);

	click_widget_panel:setPosition(pos);
	effect_hand:setPosition(pos);
	effect_circle:setPosition(pos);

	cloneWidget = iconPanel:clone();
	cloneWidget:setEnabled(true);
	click_widget_panel:addChild(cloneWidget);
	cloneWidget:setAnchorPoint(_G.Vec2(0, 0));
	cloneWidget:setPosition(_G.Vec2(0, 0));

	--隐藏掉原来界面的控件
	iconPanel:setVisible(false);

	_G.SuperTools():removeWidgetEffect(effect_hand);
	_G.SuperTools():removeWidgetEffect(effect_circle);
	_G.SuperTools():playUiEffectNode(40067, effect_hand);
	_G.SuperTools():playUiEffectNode(40066, effect_circle);
end