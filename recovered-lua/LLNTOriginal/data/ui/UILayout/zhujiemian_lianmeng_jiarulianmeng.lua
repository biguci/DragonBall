
local ItemLayout = nil;
local arrowNums = nil;
local iconid = nil;
local jsonstr = nil;
local lmTab = {};

local id = {}
local name = {}
local lv = {}
local icon = {}
local purpose = {}
local cursize = {}
local maxsize = {}
local minJoinLv = {}
local joinWay = {}
local reqJoin = {}
local lm_icon = nil;
local curpage = nil;
local maxpage = nil;

function init()
	local rootNode = this:getLayout();
	local layer = _G.UIManager():getUIViewByName("Item_lianmeng_jiarulianmeng"):getLayout():findChildByName("itemlayout");
	ItemLayout = _G.CTypeCast:cast_Layout(layer);

	creat_lm = _G.CTypeCast:findButton(rootNode, "creat_lm");
	chuanjianlm_txt = _G.CTypeCast:findImageView(rootNode, "chuanjianlm_txt");
	join_lm = _G.CTypeCast:findButton(rootNode, "join_lm");
	jiarulm_txt = _G.CTypeCast:findImageView(rootNode, "jiarulm_txt");
	lianmeng_namestr = _G.CTypeCast:findTextField(rootNode, "lianmeng_namestr");
	lm_icon_change = _G.CTypeCast:findButton(rootNode, "lm_icon_change");
	join_way_txt = _G.CTypeCast:findText(rootNode, "join_way_txt"); 
	join_way_up = _G.CTypeCast:findButton(rootNode, "join_way_up");
	join_way_down = _G.CTypeCast:findButton(rootNode, "join_way_down");
	creat_lm_Btn = _G.CTypeCast:findButton(rootNode, "creat_lm_Btn");
	hz_text = _G.CTypeCast:findImageView(rootNode, "hz_text");
	diamond_txt = _G.CTypeCast:findText(rootNode, "diamond_txt");
	join_lm_close = _G.CTypeCast:findButton(rootNode, "join_lm_close");
	lm_icon = _G.CTypeCast:findImageView(rootNode, "lm_icon");
	chuangjianlianmeng = _G.CTypeCast:findLayout(rootNode, "chuangjianlianmeng");
	join_lm_list = _G.CTypeCast:findListView(rootNode, "join_lm_list");
	page_down_btn = _G.CTypeCast:findButton(rootNode,"page_down_btn")
	page_up_btn = _G.CTypeCast:findButton(rootNode,"page_up_btn")

	tong_name_txt = _G.CTypeCast:findText(rootNode, "tong_name_txt"); 
	tong_icon_txt = _G.CTypeCast:findText(rootNode, "tong_icon_txt"); 
	tong_condition_txt = _G.CTypeCast:findText(rootNode, "tong_condition_txt"); 
	creat_cost = _G.CTypeCast:findText(rootNode, "creat_cost"); 

	tong_name_txt:setString(_G.TextManager():getText("tong_name"))
	tong_icon_txt:setString(_G.TextManager():getText("select_tongicon"))
	tong_condition_txt:setString(_G.TextManager():getText("tong_condition"))
	creat_cost:setString(_G.TextManager():getText("creat_cost"))
	lianmeng_namestr:setPlaceHolder(_G.TextManager():getText("entername"))
	join_way_txt:setString(_G.TextManager():getText("alljoin"));

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		iconid = _arg0;
		lm_icon:loadTexture(iconid);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
	
	elseif _ue == _G.UE_UPDATE then 
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)
	if _jsonString == "" then 
		this:hide();
		return;
	end	
	jsonstr = _jsonString;
	_G.print("_jsonString..:".._jsonString)
	--creat_lm_Btn:setVisible(false);
	iconid = "7548";
	lm_icon:loadTexture("7548");
	chuangjianlianmeng:setVisible(false);
	join_lm_list:setVisible(true)
	join_lm:setEnabled(false);
	creat_lm:setEnabled(true)
	jiarulm_txt:loadTexture("8267")
	chuanjianlm_txt:loadTexture("8268")
	this:show();
	local content = _G.cjson.decode(_jsonString);
	createTongRmb = _G.tonumber(content["createTongRmb"]);
	icons = content["icons"];
	curpage = content["page"];
	maxpage = content["totalPage"];
	diamond_txt:setString(createTongRmb);
	page_up_btn:setVisible(true);
	page_down_btn:setVisible(true);
	if curpage == 1 then
		page_up_btn:setVisible(false);
	end	
	if curpage == maxpage then
		page_down_btn:setVisible(false);
	end	
	local lmTab = content["tongs"]
	_G.print("lmTab===============================".. #lmTab)

	for i=1,#lmTab do
		local v = lmTab[i]
		id[i] = v["id"]
		name[i] = v["name"]
		lv[i] = v["lv"]
		icon[i] = v["icon"]
		purpose[i] = v["purpose"]
		cursize[i] = v["cursize"]
		maxsize[i] = v["maxsize"]
		minJoinLv[i] = v["minJoinLv"]
		joinWay[i] = v["joinWay"]
		reqJoin[i] = v["reqJoin"]
	end	
	if #lmTab == 0 then 
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("notongs"), "", "", "tanchukuang");
		return;
	end	

		join_lm_list:removeAllItems();
		tableView = _G.CustomTableView:create(join_lm_list, #lmTab, ItemLayout,1);

	
	--lm_list_init(content);
end

function setTableViewCell(_layout, _index)
	_index = _index + 1;
	--local b = lmTab[_index];
	

	local union_icon  = _layout:findChildByName("union_icon");
	local union_limit  = _layout:findChildByName("union_limit");
	local union_tips  = _layout:findChildByName("union_tips");
	local union_lv  = _layout:findChildByName("union_lv");
	local join_need_lv  = _layout:findChildByName("join_need_lv");
	local union_name  = _layout:findChildByName("union_name");
	local unapply  = _layout:findChildByName("unapply");
	local apply  = _layout:findChildByName("apply");
	local applyed  = _layout:findChildByName("applyed");
	local apply_txt  = _layout:findChildByName("apply_txt");
	local join_lv_txt = _layout:findChildByName("join_lv_txt");

	union_icon  = _G.CTypeCast:cast_ImageView(union_icon);
	union_limit  = _G.CTypeCast:cast_Text(union_limit);
	union_tips  = _G.CTypeCast:cast_Text(union_tips);
	union_lv  = _G.CTypeCast:cast_TextBMFont(union_lv);
	join_need_lv  = _G.CTypeCast:cast_TextBMFont(join_need_lv);
	union_name  = _G.CTypeCast:cast_Text(union_name);
	unapply  = _G.CTypeCast:cast_ImageView(unapply);
	apply  = _G.CTypeCast:cast_Button(apply);
	applyed  = _G.CTypeCast:cast_ImageView(applyed);
	apply_txt  = _G.CTypeCast:cast_ImageView(apply_txt);
	join_lv_txt = _G.CTypeCast:cast_Text(join_lv_txt);

	join_lv_txt:setString(_G.TextManager():getText("join_tongs_lv"))
	
	_layout:setUserString("id",id[_index])
	_layout:setUserString("reqJoin",reqJoin[_index])
	if joinWay[_index] == 0 then 
		apply_txt:loadTexture("8259");
		apply:setVisible(true);
		unapply:setVisible(false);
		applyed:setVisible(false);
	end	
	if joinWay[_index] == 1 then 
		unapply:setVisible(false);
		if reqJoin[_index] == 0 then 
			apply:setVisible(true);
			applyed:setVisible(false);
			apply_txt:loadTexture("8258");
		elseif reqJoin[_index] == 1 then
			applyed:setVisible(true);
			apply:setVisible(false);
		end
	end		
	if joinWay[_index] == 2 then 
		unapply:setVisible(true);
		apply:setVisible(false);
		applyed:setVisible(false); 
	end	


	union_icon:loadTexture(icon[_index]);
	union_name:setString(name[_index])
	union_lv:setString("LV"..lv[_index])
	union_limit:setString("("..cursize[_index].."/"..maxsize[_index]..")");
	if purpose == "" then 
		union_tips:setString("...")
	else
		union_tips:setString(purpose[_index])
	end	
	join_need_lv:setString("LV"..minJoinLv[_index]);
	

end

function CustomTableViewCell_onTouch(_touchWidget, _index)
	_G.print("index: " .. _index);
	_index = _index + 1;
	local node = _touchWidget:getParent()
	node = _G.CTypeCast:cast_Layout(node)
	local name = _touchWidget:getName();
	local id = node:getUserString("id")
	local reqJoin = node:getUserString("reqJoin")
	_G.print("id...."..id)
	_G.print("reqJoin...."..reqJoin)
	if (name == "apply") then 
		_G.print("join");
		msg = "tong:reqJoinTong:"..id; -- 加入公会 马上加入 申请加入
		_G.sendC2SCmd(msg);
	elseif (name == "applyed") then				
		_G.print("unjoin");
		msg = "tong:cancelRegJoinTong:"..id; -- 取消申请
		_G.sendC2SCmd(msg);
	end	
end


--[[function lm_list_init(content)
	join_lm_list:removeAllItems();
	local lmTab = content["tongs"]
	if #lmTab == 0 then 
		_G.UIManager():FireEvent3s(_G.UE_SHOW, "Chưa có liên minh, mau tạo đi!", "", "", "tanchukuang");
		return;
	end	
	for k,v in _G.pairs(lmTab) do 
		local newLayout = ItemLayout:clone();
		join_lm_list:pushBackCustomItem(newLayout);
		local id = v["id"]
		local name = v["name"]
		local lv = v["lv"]
		local icon = v["icon"]
		local purpose = v["purpose"]
		local cursize = v["cursize"]
		local maxsize = v["maxsize"]
		local minJoinLv = v["minJoinLv"]
		local joinWay = v["joinWay"]
		local reqJoin = v["reqJoin"];
		union_icon = _G.CTypeCast:findImageView(newLayout, "union_icon");
		union_limit = _G.CTypeCast:findText(newLayout, "union_limit");
		union_tips = _G.CTypeCast:findText(newLayout, "union_tips");
		union_lv = _G.CTypeCast:findTextBMFont(newLayout, "union_lv");
		join_need_lv = _G.CTypeCast:findTextBMFont(newLayout, "join_need_lv");
		union_name = _G.CTypeCast:findText(newLayout, "union_name");
		unapply = _G.CTypeCast:findImageView(newLayout, "unapply");
		apply =  _G.CTypeCast:findButton(newLayout, "apply");
		applyed = _G.CTypeCast:findImageView(newLayout, "applyed");
		apply_txt = _G.CTypeCast:findImageView(newLayout, "apply_txt");
		applyed:setVisible(false);
		if joinWay == 0 then 
			apply_txt:loadTexture("8259");
			unapply:setVisible(false);
		elseif 	joinWay == 1 then 
			unapply:setVisible(false);
			if reqJoin == 0 then 
				applyed:setVisible(false);
				apply_txt:loadTexture("8258");
			elseif reqJoin	== 1 then
				applyed:setVisible(true);
				apply:setVisible(false);
			end	
		elseif joinWay == 2 then 
			unapply:setVisible(true);
			apply:setVisible(false);
			applyed:setVisible(false);
		end	
		newLayout:setUserString("id",id)
		newLayout:setUserString("reqJoin",reqJoin)
		
		union_icon:loadTexture(icon);
		union_name:setString(name)
		union_lv:setString("LV"..lv)
		union_limit:setString("("..cursize.."/"..maxsize..")");
		if purpose == "" then 
			union_tips:setString("...")
		else
			union_tips:setString(purpose)
		end	
		join_need_lv:setString("LV"..minJoinLv);
		
		--applyed:setVisible(false);

	end	
	join_lm_list:jumpToTop();

end	

]]--

function onClick(_sender)
	local name = _sender:getName();

	if name == "join_lm_close" then
		this:hide();
	elseif name == "creat_lm_Btn" then 
	
		local msg = "";
		local namestr = lianmeng_namestr:getString();
		_G.print(namestr);
		if namestr == "" then 
			--_G.UIManager():FireEvent1s(_G.UE_SHOW, "请输入联盟名称", "tanchukuang");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("entername"), "", "", "tanchukuang");
			return;
		end	
		msg = "tong:createTong:"..namestr..":"..iconid..":"..arrowNums;
		
		_G.print(msg)
		_G.sendC2SCmd(msg);	
	elseif name == "join_lm" then
		--creat_lm_Btn:setVisible(false);
		page_up_btn:setVisible(true);
		page_down_btn:setVisible(true);
		if curpage == 1 then
			page_up_btn:setVisible(false);
		end	
		if curpage == maxpage then
			page_down_btn:setVisible(false);
		end	
		chuangjianlianmeng:setVisible(false);
		join_lm_list:setVisible(true)
		join_lm:setEnabled(false);
		creat_lm:setEnabled(true)
		jiarulm_txt:loadTexture("8267")
		chuanjianlm_txt:loadTexture("8268")
	elseif name == "creat_lm" then 
		--creat_lm_Btn:setVisible(true);
		page_up_btn:setVisible(false);
		page_down_btn:setVisible(false);
		chuangjianlianmeng:setVisible(true);
		join_lm_list:setVisible(false);
		join_lm:setEnabled(true);
		creat_lm:setEnabled(false);
		jiarulm_txt:loadTexture("8266")
		chuanjianlm_txt:loadTexture("8269")
		arrowNums = 0; 
		iconid = "7548";
	elseif name == "join_way_down" then 
		if arrowNums == 0 then 
			return;
		else
			arrowNums = arrowNums - 1;
			chang_join_way_txt();
		end	
	elseif name == "join_way_up" then 
		if arrowNums == 2 then 
			return;
		else
			arrowNums = arrowNums + 1;
			chang_join_way_txt();
		end	

	elseif name == "lm_icon_change" then 
		_G.UIManager():FireEvent1s(_G.UE_SHOW, jsonstr, "tanchu_lianmeng_xuanzetubiao");

	elseif name == "page_up_btn" then
		curpage = curpage - 1;
		_G.sendC2SCmd("tong:openTongSystemUI:"..curpage);
	elseif name == "page_down_btn" then	
		curpage = curpage + 1;
		_G.sendC2SCmd("tong:openTongSystemUI:"..curpage);
	end	
end

function chang_join_way_txt()
	if arrowNums == 0 then
		join_way_txt:setString(_G.TextManager():getText("alljoin"));
	elseif arrowNums == 1 then
		join_way_txt:setString(_G.TextManager():getText("examine"));
	elseif arrowNums == 2 then 
		join_way_txt:setString(_G.TextManager():getText("cannotjoin"));
	end	
end


--[[function Join_onClick(_sender, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 
	local _curId = join_lm_list:getItem(_curIndex);
	_G.print(_curIndex);
	local id =_curId:getUserString("id");
	local reqJoin = _curId:getUserString("reqJoin");
	_G.print(id);
	_G.print(reqJoin);
	local msg = "";
	if reqJoin == "0" then 
		_G.print("join");
		msg = "tong:reqJoinTong:"..id; -- 加入公会 马上加入 申请加入
	elseif reqJoin == "1" then
		_G.print("unjoin");
		msg = "tong:cancelRegJoinTong:"..id; -- 取消申请
	end	
	_G.sendC2SCmd(msg);
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	--if name == "richangrenwu_list" then
	--	selectItem(_curIndex);
	--	Jiangli_onClick( _sender, _curIndex, _touchSender);
	if name == "join_lm_list" then 
		_G.print("join_lm_list");
		selectItem(_curIndex);
		Join_onClick( _sender, _curIndex, _touchSender);

	end
end

function selectItem(_row)
	
		if _row >= join_lm_list:getItemCount() or _row < 0 then
			return;
		end
		local item = join_lm_list:getItem(_row);

end]]--