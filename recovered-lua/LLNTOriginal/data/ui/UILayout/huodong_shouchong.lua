
local libao_itemlist = {};
local viplibao_itemlist = {};
local starLv;
function init()
	local rootNode = this:getLayout();

	hero_skill1 = _G.CTypeCast:findButton(rootNode, "hero_skill1");
	hero_skill2 = _G.CTypeCast:findButton(rootNode, "hero_skill2");
	hero_skill3 = _G.CTypeCast:findButton(rootNode, "hero_skill3");
	hero_skill4 = _G.CTypeCast:findButton(rootNode, "hero_skill4");
	hero_skill5 = _G.CTypeCast:findButton(rootNode, "hero_skill5");
	hero_head = _G.CTypeCast:findButton(rootNode, "hero_head");
	wukong_spine = _G.CTypeCast:findLayout(rootNode, "wukong_spine");
	chongzhi_Btn = _G.CTypeCast:findButton(rootNode, "chongzhi_Btn");
	btn_lookDetail = _G.CTypeCast:findButton(rootNode, "btn_lookDetail");
	shouchong_backBtn = _G.CTypeCast:findButton(rootNode, "shouchong_backBtn");
	look_detail_txt = _G.CTypeCast:findText(rootNode, "look_detail_txt");

	libao_itemlist = {};
	for i=1,5 do 

		libao_itemlist[i] = {};
		libao_itemlist[i][0] = _G.CTypeCast:findImageView(rootNode, "libao_itembg"..i);
		libao_itemlist[i][1] = _G.CTypeCast:findImageView(rootNode, "libao_itemicon"..i);
		libao_itemlist[i][2] = _G.CTypeCast:findImageView(rootNode, "libao_itemkuang"..i);
		libao_itemlist[i][3] = _G.CTypeCast:findText(rootNode, "libao_itemnum"..i);
		libao_itemlist[i][4] = _G.CTypeCast:findLayout(rootNode, "libao_item"..i);
		
	end 

	viplibao_itemlist = {};
	for i=1,3 do 
		viplibao_itemlist[i] = {};
		viplibao_itemlist[i][0] = _G.CTypeCast:findImageView(rootNode, "viplibao_itembg"..i);
		viplibao_itemlist[i][1] = _G.CTypeCast:findImageView(rootNode, "viplibao_itemicon"..i);
		viplibao_itemlist[i][2] = _G.CTypeCast:findImageView(rootNode, "viplibao_itemkuang"..i);
		viplibao_itemlist[i][3] = _G.CTypeCast:findText(rootNode, "viplibao_itemnum"..i);
		viplibao_itemlist[i][4] = _G.CTypeCast:findLayout(rootNode, "viplibao_item"..i);
	end	

	shoucong_tips_txt = _G.CTypeCast:findText(rootNode, "shoucong_tips_txt");

	shoucong_tips_txt:setString(_G.TextManager():getText("shoucong_tips"))
	look_detail_txt:setString(_G.TextManager():getText("look_detail"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		-- DA BO HOAN TOAN tinh nang NAP LAN DAU: khong hien man, khong gui pay:firstPayUi
		this:hide();
		return;
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("_jsonString........".._jsonString)
	local content = _G.cjson.decode(_jsonString);
    local itemTab = content["rewaeds"]
	heroId = content["heroId"];
	for k,v in _G.pairs(itemTab) do
 		local picId = v["id"]
		local itemType = v["t"];
		local nums = v["v"];
		local effId = v["effect"];
		if( itemType == 4 )	then--道具			
			
			local itemBase = _G.ItemTable():getItemById(picId);--获取物品基础属性
			photoId = itemBase.photoId;
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
  			local bgIcon = _G.getPinjieBackground(startLv);
			libao_itemlist[k][0]:loadTexture(bgIcon)
			libao_itemlist[k][1]:loadTexture(photoId)
			libao_itemlist[k][2]:loadTexture(kuangIcon)
			libao_itemlist[k][3]:setString(nums)
			libao_itemlist[k][4]:setUserString("id",picId)
		elseif( itemType == 0 )then--游戏币
			
			libao_itemlist[k][1]:loadTexture("5044")
			libao_itemlist[k][3]:setString(nums)
			libao_itemlist[k][4]:setUserString("id",0)
		elseif( itemType == 1 )then--钻石
			local itemId = 8719
			local itemBase = _G.ItemTable():getItemById(itemId);
			local startLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(startLv);
			local bgIcon = _G.getPinjieBackground(startLv);
			libao_itemlist[k][0]:loadTexture(bgIcon)
			libao_itemlist[k][1]:loadTexture("5030")
			libao_itemlist[k][2]:loadTexture(kuangIcon)
			libao_itemlist[k][3]:setString(nums)
			libao_itemlist[k][4]:setUserString("id",1)
		elseif( itemType == 2 )then--经验
			picId = 1053
		elseif( itemType == 3 )then--体力值
			picId = 1016
		elseif( itemType == 5 )then--英雄
			starLv = v["s"]
			--hero_head:loadTexturePressed(_G.heroBackgroundMap[starLv]);
			--hero_head:loadTextureNormal(_G.heroBackgroundMap[starLv]);		
			local heroData = _G.HeroTable():getItemById(nums);
			local photoid = heroData.photoId;
			local kuangIcon = _G.getPinjieColor(starLv);
			local bgIcon = _G.getPinjieBackground(starLv);
			libao_itemlist[k][0]:loadTexture(bgIcon)
			libao_itemlist[k][1]:loadTexture(photoid)
			libao_itemlist[k][2]:loadTexture(kuangIcon)
			libao_itemlist[k][3]:setVisible(false)
			libao_itemlist[k][4]:setUserString("id",nums)
		end
	end	

	local viptable =  _G.VipTable():getItemById(2);
	local rewardGift =  viptable.powerGift;
	local rewardGiftArr = _G.split(rewardGift, ";");	 
	for i,v in _G.ipairs(rewardGiftArr) do
		rewardGiftArr[i] = v; 

		if rewardGiftArr[i] ~= "" then
			local rewardItemArr = _G.split(rewardGiftArr[i], ",");
			for j,k in _G.ipairs(rewardItemArr) do
				rewardItemArr[j] = k;
			end	

				if rewardItemArr[1] == "money" then
					local itemBase = _G.ItemTable():getItemById("8717");
					local photoId = itemBase.photoId;
					local starLv = itemBase.startLv;
					local kuangIcon = _G.getPinjieColor(starLv);
					local bgIcon = _G.getPinjieBackground(starLv);
					viplibao_itemlist[i][1]:loadTexture(""..photoId);
					viplibao_itemlist[i][0]:loadTexture(""..bgIcon);
					viplibao_itemlist[i][2]:loadTexture(""..kuangIcon);

					--local money_num = rewardItemArr[2]/10000;
					viplibao_itemlist[i][3]:setText(_G.num_length_ctrl(rewardItemArr[2]));
					viplibao_itemlist[i][4]:setUserString("id","0");
				elseif rewardItemArr[1] == "hz" then
					local itemBase = _G.ItemTable():getItemById("8790");
					local photoId = itemBase.photoId;
					local starLv = itemBase.startLv;
					local kuangIcon = _G.getPinjieColor(starLv);
					local bgIcon = _G.getPinjieBackground(starLv);
					viplibao_itemlist[i][1]:loadTexture(""..photoId);
					viplibao_itemlist[i][0]:loadTexture(""..bgIcon);
					viplibao_itemlist[i][2]:loadTexture(""..kuangIcon);
					
					viplibao_itemlist[i][3]:setText(rewardItemArr[2]);
					viplibao_itemlist[i][4]:setUserString("id","3");
				elseif rewardItemArr[1] == "item" then
					local itemBase = _G.ItemTable():getItemById(rewardItemArr[2]);
					local photoId = itemBase.photoId;
					local starLv = itemBase.startLv;
					local kuangIcon = _G.getPinjieColor(starLv);
					local bgIcon = _G.getPinjieBackground(starLv);
					viplibao_itemlist[i][1]:loadTexture(""..photoId);
					viplibao_itemlist[i][0]:loadTexture(""..bgIcon);
					viplibao_itemlist[i][2]:loadTexture(""..kuangIcon);
					viplibao_itemlist[i][3]:setText(rewardItemArr[3]);
					viplibao_itemlist[i][4]:setUserString("id",""..rewardItemArr[2]);
				end
		end
	end

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "shouchong_backBtn" then
		_G.SuperTools():removeSpine(wukong_spine, "jiemian_wukong");
		_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		this:hide();
	elseif name =="chongzhi_Btn" then
		
		_G.UIManager():FireEvent(_G.UE_SHOW, "chongzhi");
		this:hide();
	elseif name == "libao_item1" then
		_G.UIManager():FireEvent2f(_G.UE_SHOW, heroId, starLv,"tanchu_tips");
	elseif name == "libao_item2" then
		local id = libao_itemlist[2][4]:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name == "libao_item3" then
		local id = libao_itemlist[3][4]:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name == "libao_item4" then
		local id = libao_itemlist[4][4]:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name == "libao_item5" then
		local id = libao_itemlist[5][4]:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name == "viplibao_item1" then
		local id = viplibao_itemlist[1][4]:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name == "viplibao_item2" then
		local id = viplibao_itemlist[2][4]:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name == "viplibao_item3" then
		local id = viplibao_itemlist[3][4]:getUserString("id")
		_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
	elseif name == "hero_skill1" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "101101", "Tips_jineng");
	elseif name == "hero_skill2" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "101201", "Tips_jineng");
	elseif name == "hero_skill3" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "101301", "Tips_jineng");
	elseif name == "hero_skill4" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "101401", "Tips_jineng");
	elseif name == "hero_skill5" then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, "101501", "Tips_jineng");
	elseif name == "hero_head" or name == "btn_lookDetail" then
		_G.UIManager():FireEvent2f(_G.UE_SHOW, heroId, starLv,"tanchu_tips");								
	end	

end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	--_sender 对应list , _touchSender 对应点中的控件 

end