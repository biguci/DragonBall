--- for zqy --！


local bbd_name = {};
local bbd_star = {}
local bbd_bg = {}
local Star = {5227,5228,5229}

local bbd_item_bg = {}
local bbd_item_pt = {}
local bbd_item_k = {}
local bbd_item_n = {}
local bbd_item = {}

local leftJoinCount
local saveId
local flag

local rootNode;
local bbd_number;
local refresh_rmb;
local bbd_refreshBtn = nil;

function init()
	rootNode = this:getLayout();
	bbd_name[1] = _G.CTypeCast:findImageView(rootNode, "bbd_name1");
	bbd_name[2] = _G.CTypeCast:findImageView(rootNode, "bbd_name2");
	bbd_name[3] = _G.CTypeCast:findImageView(rootNode, "bbd_name3");

	bbd_star[1] = _G.CTypeCast:findImageView(rootNode, "bbd_star1");
	bbd_star[2] = _G.CTypeCast:findImageView(rootNode, "bbd_star2");
	bbd_star[3] = _G.CTypeCast:findImageView(rootNode, "bbd_star3");

	bbd_bg[1] = _G.CTypeCast:findButton(rootNode, "bbd_bg1");
	bbd_bg[2] = _G.CTypeCast:findButton(rootNode, "bbd_bg2");
	bbd_bg[3] = _G.CTypeCast:findButton(rootNode, "bbd_bg3");

	bbd_item_bg[1] = _G.CTypeCast:findImageView(rootNode, "bbd1_item1_bg");
	bbd_item_bg[2] = _G.CTypeCast:findImageView(rootNode, "bbd1_item2_bg");
	bbd_item_bg[3] = _G.CTypeCast:findImageView(rootNode, "bbd1_item3_bg");
	bbd_item_bg[4] = _G.CTypeCast:findImageView(rootNode, "bbd2_item1_bg");
	bbd_item_bg[5] = _G.CTypeCast:findImageView(rootNode, "bbd2_item2_bg");
	bbd_item_bg[6] = _G.CTypeCast:findImageView(rootNode, "bbd2_item3_bg");
	bbd_item_bg[7] = _G.CTypeCast:findImageView(rootNode, "bbd3_item1_bg");
	bbd_item_bg[8] = _G.CTypeCast:findImageView(rootNode, "bbd3_item2_bg");
	bbd_item_bg[9] = _G.CTypeCast:findImageView(rootNode, "bbd3_item3_bg");

	bbd_item_pt[1] =  _G.CTypeCast:findImageView(rootNode, "bbd1_item1_pt");
	bbd_item_pt[2] =  _G.CTypeCast:findImageView(rootNode, "bbd1_item2_pt");
	bbd_item_pt[3] =  _G.CTypeCast:findImageView(rootNode, "bbd1_item3_pt");
	bbd_item_pt[4] =  _G.CTypeCast:findImageView(rootNode, "bbd2_item1_pt");
	bbd_item_pt[5] =  _G.CTypeCast:findImageView(rootNode, "bbd2_item2_pt");
	bbd_item_pt[6] =  _G.CTypeCast:findImageView(rootNode, "bbd2_item3_pt");
	bbd_item_pt[7] =  _G.CTypeCast:findImageView(rootNode, "bbd3_item1_pt");
	bbd_item_pt[8] =  _G.CTypeCast:findImageView(rootNode, "bbd3_item2_pt");
	bbd_item_pt[9] =  _G.CTypeCast:findImageView(rootNode, "bbd3_item3_pt");

	bbd_item_k[1] = _G.CTypeCast:findImageView(rootNode, "bbd1_item1_k");
	bbd_item_k[2] = _G.CTypeCast:findImageView(rootNode, "bbd1_item2_k");
	bbd_item_k[3] = _G.CTypeCast:findImageView(rootNode, "bbd1_item3_k");
	bbd_item_k[4] = _G.CTypeCast:findImageView(rootNode, "bbd2_item1_k");
	bbd_item_k[5] = _G.CTypeCast:findImageView(rootNode, "bbd2_item2_k");
	bbd_item_k[6] = _G.CTypeCast:findImageView(rootNode, "bbd2_item3_k");
	bbd_item_k[7] = _G.CTypeCast:findImageView(rootNode, "bbd3_item1_k");
	bbd_item_k[8] = _G.CTypeCast:findImageView(rootNode, "bbd3_item2_k");
	bbd_item_k[9] = _G.CTypeCast:findImageView(rootNode, "bbd3_item3_k");

	bbd_item_n[1] = _G.CTypeCast:findTextBMFont(rootNode, "bbd1_item1_n");
	bbd_item_n[2] = _G.CTypeCast:findTextBMFont(rootNode, "bbd1_item2_n");
	bbd_item_n[3] = _G.CTypeCast:findTextBMFont(rootNode, "bbd1_item3_n");
	bbd_item_n[4] = _G.CTypeCast:findTextBMFont(rootNode, "bbd2_item1_n");
	bbd_item_n[5] = _G.CTypeCast:findTextBMFont(rootNode, "bbd2_item2_n");
	bbd_item_n[6] = _G.CTypeCast:findTextBMFont(rootNode, "bbd2_item3_n");
	bbd_item_n[7] = _G.CTypeCast:findTextBMFont(rootNode, "bbd3_item1_n");
	bbd_item_n[8] = _G.CTypeCast:findTextBMFont(rootNode, "bbd3_item2_n");
	bbd_item_n[9] = _G.CTypeCast:findTextBMFont(rootNode, "bbd3_item3_n");

	bbd_item[1] = _G.CTypeCast:findLayout(rootNode, "bbd1_item1");
	bbd_item[2] = _G.CTypeCast:findLayout(rootNode, "bbd1_item2");
	bbd_item[3] = _G.CTypeCast:findLayout(rootNode, "bbd1_item3");
	bbd_item[4] = _G.CTypeCast:findLayout(rootNode, "bbd2_item1");
	bbd_item[5] = _G.CTypeCast:findLayout(rootNode, "bbd2_item2");
	bbd_item[6] = _G.CTypeCast:findLayout(rootNode, "bbd2_item3");
	bbd_item[7] = _G.CTypeCast:findLayout(rootNode, "bbd3_item1");
	bbd_item[8] = _G.CTypeCast:findLayout(rootNode, "bbd3_item2");
	bbd_item[9] = _G.CTypeCast:findLayout(rootNode, "bbd3_item3");

	bbd_number = _G.CTypeCast:findText(rootNode, "bbd_number");
	refresh_rmb = _G.CTypeCast:findTextBMFont(rootNode, "refresh_rmb");
	bbd_refreshBtn = _G.CTypeCast:findButton(rootNode, "bbd_refreshBtn");

	babidi_tips_txt =  _G.CTypeCast:findText(rootNode, "babidi_tips_txt");

	babidi_tips_txt:setString(_G.TextManager():getText("left_count"))
	--saveId = nil;

end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		_G.sendC2SCmd("qiyu:openUi");
		_G.SuperTools():showDamper_Net(true);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_UPDATE then
		flag = 1;
		_G.sendC2SCmd("qiyu:openUi");
		_G.SuperTools():showDamper_Net(true);
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("-----babidi loadjson-----");
	initdata(_jsonString);
	_G.battle_setFightType(6);
end

function initdata( _jsonString )

	local content =_G.cjson.decode(_jsonString);

	local resp = _G.tonumber(content["resp"])
	if resp == 0 then      
	    for loop = 1,9 do
			bbd_item[loop]:setVisible(false);
		end                                                                        -- 打开下发
		babidi_json_deal(_jsonString);
	elseif resp == 1 then
		for loop = 1,9 do
			bbd_item[loop]:setVisible(false);
		end                                                                              -- 刷新
		babidi_json_deal(_jsonString);
	elseif resp == 2 then                                                                              -- 符合条件可以进入选人界面	
		local isOk, fightList = getHeroFightList();                                                    -- 获取英雄战斗列表
		if isOk then
			_G.print("qiyu:enterCopy:"..saveId..":"..fightList);
			_G.CPacketManager:sendC2SCmd("qiyu:enterCopy:"..saveId..":"..fightList);
			_G.SuperTools():showDamper_Net(true);
		end
	end

		bbd_refreshBtn:setEnabled(true);
		bbd_bg[1]:setEnabled(true);
		bbd_bg[2]:setEnabled(true);
		bbd_bg[3]:setEnabled(true);

	-- 避免刷新界面 有进入界面的缩放效果	
	if(this:isShow() == false) then
		this:show();
	end

	local srcUIName = this:getUserString("SrcUIName", false);
	if(srcUIName ~= "") then
		if(srcUIName == "huodong_qitiankuanghuan") then
			_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
			_G.UIManager():FireEvent(_G.UE_HIDE, "main");
		else
			_G.UIManager():FireEvent(_G.UE_HIDE, srcUIName);
		end
	else
		
	end
end

function babidi_json_deal(_jsonString)
	-- body
	_G.SuperTools():removeUIEffect(this:getName());
	_G.print("--- _jsonString : ".._jsonString);
	--去除常驻特效
	--_G.SuperTools():playUiEffectNode(40028,bbd_effcet1, this:getName())
	--_G.SuperTools():playUiEffectNode(40028,bbd_effcet2, this:getName())
	--_G.SuperTools():playUiEffectNode(40028,bbd_effcet3, this:getName())

	local content =_G.cjson.decode(_jsonString);
	
	leftJoinCount = _G.tonumber(content["leftJoinCount"]);                 --leftJoinCount : 剩余参与次数
	local nextCost = _G.tonumber(content["nextCost"]);                     --nextCost--刷新的钻石数
	refresh_rmb:setText(""..nextCost);
	bbd_number:setText(""..leftJoinCount);

	local itemTab = content["copyInfo"]
	for k,v in _G.pairs(itemTab) do
		local bbdId = v["copyId"];
		local star = _G.tonumber(v["star"]);
		local icon = v["icon"]
		local pic = v["pic"]
		local rewardTab = v["rewards"]
		_G.print("bbdid:"..bbdId.." --k:"..k);
		bbd_star[k]:loadTexture(""..Star[star]);
		bbd_bg[k]:loadTextureNormal(""..icon);
		bbd_bg[k]:loadTexturePressed(""..icon);
		bbd_bg[k]:loadTextureDisabled(""..icon);
		bbd_bg[k]:setUserString("id",bbdId);
		bbd_name[k]:loadTexture(""..pic);

		for i,j in _G.pairs(rewardTab) do
			local itemtype = j["t"];
			local id = j["id"];
			local num = j["v"];
			local lv = j["s"];

			local itemBase = _G.ItemTable():getItemById(id);
			local photoId = itemBase.photoId;
			local starLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(starLv);
			local bgIcon = _G.getPinjieBackground(starLv);

			--道具栏
			if k == 1 then 
				bbd_item[i]:setVisible(true);
				bbd_item_pt[i]:loadTexture(""..photoId);
				bbd_item_bg[i]:loadTexture(""..bgIcon);
				bbd_item_k[i]:loadTexture(""..kuangIcon);
				bbd_item_n[i]:setText("x"..num);
				bbd_item[i]:setUserString("id",id);
			elseif k == 2 then
				bbd_item[i+3]:setVisible(true);
				bbd_item_pt[i+3]:loadTexture(""..photoId);
				bbd_item_bg[i+3]:loadTexture(""..bgIcon);
				bbd_item_k[i+3]:loadTexture(""..kuangIcon);
				bbd_item_n[i+3]:setText("x"..num);
				bbd_item[i+3]:setUserString("id",id);
			elseif k == 3 then
				bbd_item[i+6]:setVisible(true);
				bbd_item_pt[i+6]:loadTexture(""..photoId);
				bbd_item_bg[i+6]:loadTexture(""..bgIcon);
				bbd_item_k[i+6]:loadTexture(""..kuangIcon);
				bbd_item_n[i+6]:setText("x"..num);
				bbd_item[i+6]:setUserString("id",id);
			end
		end
	end
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========onClick name:"..name);
	if name == "bbd_back_main" then
		local srcUIName = this:getUserString("SrcUIName", true);
		_G.print("srcUIName:" .. srcUIName);
		if(srcUIName ~= "") then
			if(srcUIName == "huodong_qitiankuanghuan") then
				_G.UIManager():FireEvent(_G.UE_SHOW, "main");
				_G.UIManager():FireEvent(_G.UE_UPDATE_DATA, srcUIName);  --update,qitian记录点击的日和组
			else
				_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
			end
		end
		flag = 0;
		this:close();
	elseif name == "bbd_refreshBtn" then
		if leftJoinCount > 0 then 
			re_effect_delay();
		else 
			local content = _G.TextManager():getText("challenge");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
		end
	elseif name == "bbd_tip_btn" then
		bbd_tip_btn_onClicked();	
	elseif name == "bbd_bg1" or name == "bbd_bg2" or name == "bbd_bg3" then 				--进入战斗页面
		bbd_fight_onClicked(_sender)
	else
		for loop = 1 ,9 do 																	--道具详情
			if name == bbd_item[loop]:getName() then
				bbd_item_tip(_sender);
			end
		end
	end
end

function bbd_item_tip(_sender)
 	-- body
 	local id = _sender:getUserString("id");
	_G.print("=========== id:"..id);
	_G.UIManager():FireEvent1s(_G.UE_SHOW, id, "tanchu_tips");
end 

function bbd_refreshBtn_onClicked()
	-- body
	bbd_bg[1]:setEnabled(true);
	bbd_bg[2]:setEnabled(true);
	bbd_bg[3]:setEnabled(true);
	_G.sendC2SCmd("qiyu:resetUi");
	_G.SuperTools():showDamper_Net(true);
end

function bbd_fight_onClicked(_sender)
	-- body
	local id = _sender:getUserString("id");
	if id ~= "" then
		saveId = id;
		local msg = "qiyu:enterUi:"..id
		_G.sendC2SCmd(msg);
		_G.SuperTools():showDamper_Net(true);
		--保存进入战斗前需要隐藏的脚本名，战斗加载过程中会隐藏
		--
		_G.UIManager():addFightHideUI("fuben_babidifeichuan");
	end
end

-- 获取当前的英雄列表
function getHeroFightList()
	local teamSize =  _G.TeamManager():getMemberNum();
		local str = "";
		local isNull = true;
		for i=0, teamSize-1 do
			local heroId = _G.TeamManager():getHeroIdByIndex(i);
			str = str..heroId;
			if i ~= teamSize-1 then
				str = str.."#";
			end

			if heroId ~= "-1" then
				isNull = false;
			end
		end

		if(isNull) then
			local content = _G.TextManager():getText("nohero");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, content, "", "", "tanchukuang");
			return false, str;
		end

	return true, str;
end

function bbd_tip_btn_onClicked()
	_G.UIManager():FireEvent1s(_G.UE_SHOW,"qiyu","tanchu_zuiqiangwangzhe_guizeshuoming");
end

function re_effect_delay()
	flag = 1 ;
	bbd_refreshBtn:setEnabled(false);
	bbd_bg[1]:setEnabled(false);
	bbd_bg[2]:setEnabled(false);
	bbd_bg[2]:setEnabled(false);

	local zuanshi = _G.tonumber(_G.UserManager():getRmb());
	if zuanshi >= 10 then
		_G.SuperTools():playUiEffectNode(40029,re_effect1, this:getName());
		_G.SuperTools():playUiEffectNode(40029,re_effect2, this:getName());
		_G.SuperTools():playUiEffectNode(40029,re_effect3, this:getName());
		_G.MyTimer():registerAgent("oneKeyForge1", "bbd_refreshBtn_onClicked", this:getName(), 0.5, 1, false);
	else
		bbd_refreshBtn_onClicked();
	end
end