
local ismusicopen = true
local isaudioopen = true
local timestr = {};

local notifyed1 = true;
local notifyed2 = true;
local notifyed3 = true;

local notifyedId;

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_shezhi_xitong"):getLayout():findChildByName("itemlayout");
	notifyedItem = _G.CTypeCast:cast_Layout(layer);

	sys_setting_close_Btn = _G.CTypeCast:findButton(rootNode, "sys_setting_close_Btn");
	music_setting_Btn = _G.CTypeCast:findButton(rootNode, "music_setting_Btn");
	audio_setting_Btn = _G.CTypeCast:findButton(rootNode, "audio_setting_Btn");
	notifyed1_Btn = _G.CTypeCast:findButton(rootNode, "notifyed1_Btn");
	notifyed2_Btn = _G.CTypeCast:findButton(rootNode, "notifyed2_Btn");
	notifyed3_Btn = _G.CTypeCast:findButton(rootNode, "notifyed3_Btn");

	setting_txt = _G.CTypeCast:findText(rootNode, "setting_txt");
	notifyed_time_txt1 = _G.CTypeCast:findText(rootNode, "notifyed_time_txt1");
	notifyed_time_txt2 = _G.CTypeCast:findText(rootNode, "notifyed_time_txt2");
	notifyed_time_txt3 = _G.CTypeCast:findText(rootNode, "notifyed_time_txt3");
	setting_music_txt = _G.CTypeCast:findText(rootNode, "setting_music_txt");
	setting_audio_txt = _G.CTypeCast:findText(rootNode, "setting_audio_txt");


	setting_txt:setString(_G.TextManager():getText("setting_txt"))
	notifyed_time_txt1:setString(_G.TextManager():getText("12tips"))
	notifyed_time_txt2:setString(_G.TextManager():getText("18tips"))
	notifyed_time_txt3:setString(_G.TextManager():getText("21tips"))
	setting_music_txt:setString(_G.TextManager():getText("music"))
	setting_audio_txt:setString(_G.TextManager():getText("audio"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		ismusicopen  = _G.AudioManager():getIsPlayBgMusic();
		isaudioopen = _G.AudioManager():getIsPlayEffect();
		if ismusicopen == true then 
			music_setting_Btn:loadTexturePressed("5117")
			music_setting_Btn:loadTextureNormal("5116")
		elseif ismusicopen == false then	
			music_setting_Btn:loadTexturePressed("5116")
			music_setting_Btn:loadTextureNormal("5117")
		end	
		--notifyed_addItem_deal()
		if isaudioopen == true then 	
				
			audio_setting_Btn:loadTexturePressed("5117")
			audio_setting_Btn:loadTextureNormal("5116")
		elseif 	isaudioopen == false then
			audio_setting_Btn:loadTexturePressed("5116")
			audio_setting_Btn:loadTextureNormal("5117")	
		end	
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)	
	if _jsonString == nil then
        return;
    end
    _G.print(_jsonString)
    local content = _G.cjson.decode(_jsonString);
    local name = content["name"]

    
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "sys_setting_close_Btn" then
		--this:hide()
		this:close()
	elseif name == "music_setting_Btn" then
		if ismusicopen == true then 
			ismusicopen = false
			_G.print("music is close")
			music_setting_Btn:loadTexturePressed("5116")
			music_setting_Btn:loadTextureNormal("5117")
			_G.AudioManager():setPlayBgMusic(false)
		elseif 	ismusicopen == false then 
			ismusicopen = true
			music_setting_Btn:loadTexturePressed("5117")
			music_setting_Btn:loadTextureNormal("5116")
			_G.AudioManager():setPlayBgMusic(true)
			if ismusicopen then
				_G.AudioManager():playBackgroundSound("home", true);
			end
			_G.print("music is open")
		end	
		
	elseif name == "audio_setting_Btn" then
		if isaudioopen == true then 
			isaudioopen = false
			audio_setting_Btn:loadTexturePressed("5116")
			audio_setting_Btn:loadTextureNormal("5117")
			_G.AudioManager():setPlayEffect(false)
			_G.print("audio is close")
		elseif 	isaudioopen == false then
			isaudioopen = true
			audio_setting_Btn:loadTexturePressed("5117")
			audio_setting_Btn:loadTextureNormal("5116")
			_G.AudioManager():setPlayEffect(true)
			_G.print("audio is open")
		end	
		_G.print("I am audio setting")
	elseif name == "notifyed1_Btn" then 
		if notifyed1 == true then
			notifyed1_Btn:loadTexturePressed("5116")
			notifyed1_Btn:loadTextureNormal("5117")
			notifyed1 = false
			local msg = "player:modifySystemSetting:0:false"
			_G.CPacketManager:sendC2SCmd(msg)
			_G.SuperTools():showDamper_Net(true);
		elseif notifyed1 == false then
			notifyed1_Btn:loadTexturePressed("5117")
			notifyed1_Btn:loadTextureNormal("5116")
			notifyed1 = true
			local msg = "player:modifySystemSetting:0:true"
			_G.CPacketManager:sendC2SCmd(msg)		
			_G.SuperTools():showDamper_Net(true);		
		end
		
	elseif name == "notifyed2_Btn" then 
		if notifyed2 == true then
			notifyed2_Btn:loadTexturePressed("5116")
			notifyed2_Btn:loadTextureNormal("5117")
			notifyed2 = false
			local msg = "player:modifySystemSetting:1:false"
			_G.CPacketManager:sendC2SCmd(msg)
			_G.SuperTools():showDamper_Net(true);
		elseif notifyed2 == false then
			notifyed2_Btn:loadTexturePressed("5117")
			notifyed2_Btn:loadTextureNormal("5116")
			notifyed2 = true		
			local msg = "player:modifySystemSetting:1:true"
			_G.CPacketManager:sendC2SCmd(msg)		
			_G.SuperTools():showDamper_Net(true);
		end
		
	elseif name == "notifyed3_Btn" then
		if notifyed3 == true then
			notifyed3_Btn:loadTexturePressed("5116")
			notifyed3_Btn:loadTextureNormal("5117")
			notifyed3 = false
			local msg = "player:modifySystemSetting:2:false"
			_G.CPacketManager:sendC2SCmd(msg)
			_G.SuperTools():showDamper_Net(true);
		elseif notifyed3 == false then
			notifyed3_Btn:loadTexturePressed("5117")
			notifyed3_Btn:loadTextureNormal("5116")
			notifyed3 = true		
			local msg = "player:modifySystemSetting:2:true"
			_G.CPacketManager:sendC2SCmd(msg)		
			_G.SuperTools():showDamper_Net(true);
		end
		
	end	

end

--[[function notifyed_addItem_deal()
	notifyed_list:removeAllItems();

	for i = 0,2 do 
		local newLayout = notifyedItem:clone();
		notifyed_time_txt = _G.CTypeCast:findText(newLayout, "notifyed_time_txt");
		notifyed_Btn = _G.CTypeCast:findButton(newLayout, "notifyed_Btn");
		notifyed_list:pushBackCustomItem(newLayout);
		notifyed_time_txt:setText(timestr[i]);	
		newLayout:setUserString("notifyedId",i)
		_G.print(notifyed1)
		_G.print(notifyed2)
		_G.print(notifyed3)
		if _G.tonumber(notifyedId) == i then
			if notifyedId == "0" then
				if notifyed1 == true then
					notifyed_Btn:loadTexturePressed("5117")
					notifyed_Btn:loadTextureNormal("5116")
				
				elseif notifyed1 == false then
					notifyed_Btn:loadTexturePressed("5116")
					notifyed_Btn:loadTextureNormal("5117")
						
				end
			elseif notifyedId == "1" then	
				if notifyed2 == true then
					notifyed_Btn:loadTexturePressed("5117")
					notifyed_Btn:loadTextureNormal("5116")
					
				elseif notifyed2 == false then
					notifyed_Btn:loadTexturePressed("5116")
					notifyed_Btn:loadTextureNormal("5117")
					
				end	
			elseif notifyedId == "2" then	
				if notifyed3 == true then
					notifyed_Btn:loadTexturePressed("5117")
					notifyed_Btn:loadTextureNormal("5116")
					
				elseif notifyed3 == false then
					notifyed_Btn:loadTexturePressed("5116")
					notifyed_Btn:loadTextureNormal("5117")
					
				end
			end
		else
		
		end	
	end
		
end	



function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local name = _sender:getName();
	if name == "notifyed_list" then
		selectItem(_curIndex);
		notifyed_setting_onClick( _sender, _curIndex, _touchSender);
	end
end

function selectItem(_row)
	if _row >= notifyed_list:getItemCount() or _row < 0 then
		return;
	end
	local item = notifyed_list:getItem(_row);

end


function notifyed_setting_onClick(_sender, _curIndex, _touchSender)
	local _curId = notifyed_list:getItem(_curIndex);
	 notifyedId =_curId:getUserString("notifyedId");
	
	
	_G.print("notifyedId"..notifyedId)
	if notifyedId == "0" then 
		if notifyed1 == true then
				
			notifyed1 = false
			
		elseif notifyed1 == false then
			
			notifyed1 = true
			
		end	
		
	elseif notifyedId == "1" then
		if notifyed2 == true then
			
			notifyed2 = false
			
		elseif notifyed2 == false then
			
			notifyed2 = true	
			
		end	
		
	elseif notifyedId == "2" then
		if notifyed3 == true then
			
			notifyed3 = false
			
		elseif notifyed3 == false then
			
			notifyed3 = true	
			
		end	
		
	end	
	notifyed_addItem_deal()
end	

]]--