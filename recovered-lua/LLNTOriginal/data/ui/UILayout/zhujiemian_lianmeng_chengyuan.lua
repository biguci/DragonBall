
local uuid = {};
local name = {};
local gs = {};
local score = {};
local isFighter = {};
local icon = {};
local lv = {};
local mtype;
function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_chengyuan1"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	member_selected = _G.CTypeCast:findButton(rootNode, "member_selected");
	member_selected_txt = _G.CTypeCast:findImageView(rootNode, "member_selected_txt");
	member_all = _G.CTypeCast:findButton(rootNode, "member_all");
	member_all_txt = _G.CTypeCast:findImageView(rootNode, "member_all_txt");
	select_member_back = _G.CTypeCast:findButton(rootNode, "select_member_back");
	member_list = _G.CTypeCast:findListView(rootNode, "member_list");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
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
	local content = _G.cjson.decode(_jsonString);
	mtype = content["type"];
	local canchoose = content["canChoose"]
	if canchoose == 0 then 	
		local chooseCount = content["chooseCount"];
		if chooseCount == 0 then
			if (this:isShow()==false) then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("noselectman"), "", "", "tanchukuang");
			end
		end	
	end	
	local members = content["members"];
	if mtype == 0 then
		member_all_txt:loadTexture("8457")
		member_selected_txt:loadTexture("8492")
		member_all:setEnabled(false);
		member_selected:setEnabled(true);
	end
	for i=1,#members do 
		local v = members[i];
		uuid[i] = v["uuid"]
		name[i] = v["name"]
		gs[i] = v["gs"]
		score[i] = v["score"]
		icon[i] = v["icon"]
		lv[i] = v["lv"]
		if mtype == 0 then 
			isFighter[i] = v["isFighter"];            --已选择，1是 0不是
		end	
	end	

	member_list:removeAllItems();
	tableView = _G.CustomTableView:create(member_list, #members, ItemLayout,1);
	this:show();
end


function setTableViewCell(_layout, _index)
	_index = _index + 1;
	--local b = lmTab[_index];
	
	local role_icon  = _layout:findChildByName("role_icon");
	local role_lv  = _layout:findChildByName("role_lv");
	local role_name  = _layout:findChildByName("role_name");
	local role_Fight  = _layout:findChildByName("role_Fight");
	local role_score  = _layout:findChildByName("role_score");
	local select_btn  = _layout:findChildByName("select_btn");
	local select_txt  = _layout:findChildByName("select_txt");
	
	role_icon  = _G.CTypeCast:cast_ImageView(role_icon);
	role_lv  = _G.CTypeCast:cast_TextBMFont(role_lv);
	role_name  = _G.CTypeCast:cast_Text(role_name);
	role_Fight  = _G.CTypeCast:cast_TextBMFont(role_Fight);
	role_score  = _G.CTypeCast:cast_Text(role_score);
	select_btn  = _G.CTypeCast:cast_Button(select_btn);
	select_txt  = _G.CTypeCast:cast_ImageView(select_txt);
	
	_layout:setUserString("uuid",uuid[_index])

	role_icon:loadTexture(icon[_index]);
	role_lv:setString("LV"..lv[_index]);
	role_name:setString(name[_index]);
	role_Fight:setString(gs[_index]);
	role_score:setString(score[_index]);
	if mtype == 0 then
		if isFighter[_index] == 0 then
			select_txt:loadTexture("8503");
		elseif	isFighter[_index] == 1  then
			select_txt:loadTexture("8502");
		end	
	else
			select_txt:loadTexture("8502");
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "select_member_back" then 
		--this:hide();
		this:close();
	elseif name == "member_all" then 	
		_G.sendC2SCmd("tongWar:openFinalsChooseMain:0");
		member_all_txt:loadTexture("8457")
		member_selected_txt:loadTexture("8492")
		member_all:setEnabled(false);
		member_selected:setEnabled(true);
	elseif name == "member_selected" then 	
		_G.sendC2SCmd("tongWar:openFinalsChooseMain:1");
		member_selected_txt:loadTexture("8493")
		member_all_txt:loadTexture("8456")
		member_selected:setEnabled(false);
		member_all:setEnabled(true);
	end	
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end


function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("index: " .. _index);
	_index = _index + 1;
	local node = _touchWidget:getParent()
	node = _G.CTypeCast:cast_Layout(node)
	local name = _touchWidget:getName();
	local uuid = node:getUserString("uuid")
	
	_G.print("uuid...."..uuid)
	
	if (name == "select_btn") then 
		if mtype == 0 then 
			_G.print("1111111....")
			if isFighter[_index] == 0 then
				_G.print("222222....")
				_G.sendC2SCmd("tongWar:finalsChooseTeam:"..uuid..":"..mtype)
			elseif isFighter[_index] == 1 then
				_G.print("3333333....")
				_G.sendC2SCmd("tongWar:finalsCancelChooseTeam:"..uuid..":"..mtype)
			end	
			_G.sendC2SCmd("tongWar:openFinalsChooseMain:0");
		elseif mtype == 1 then 
			_G.sendC2SCmd("tongWar:finalsCancelChooseTeam:"..uuid..":"..mtype)
			_G.sendC2SCmd("tongWar:openFinalsChooseMain:1");
		end	
				
	end	
end