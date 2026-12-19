
--===================--龙珠扭蛋--====================
local table_1 = {{10004, "Tiểu Gohan"}, {10009, "Yamcha"}, {10011, "Bulma"}, {10012, "Chaozu"}, {10013, "Raditz"}, {10014, "Nappa"}, {10017, "Recoom"}
, {10018, "Batou"}, {10019, "Jeice"}, {10020, "Guldo"}, {10023, "Ô long"}, {10024, "Puar"}, {10025, "Lunch"}, {10028, "Đại Thúc"}};
--===================--钻石扭蛋--====================
local table_1_2 = {{10022, "黄金弗利萨"},{10016, "弗利萨(终)"},{10026, "沙鲁"},{10001, "小悟空"},--[[{10006, "比克"},{10015, "弗利萨(初)"},--]]{10005, "克林"},
{10008, "Tien Shinhan"},{10004, "Tiểu Gohan"},{10009, "Yamcha"},{10011, "Bulma"},{10012, "Chaozu"},{10013, "Raditz"},{10014, "Nappa"},{10017, "Recoom"},
{10018, "Batou"},{10019, "Jeice"},{10020, "Guldo"}};	
--===================--战斗关卡6~10--====================
local table_2 = {{10005, "Krillin"}};
--===================--巴比迪飞船--====================
local table_3 = {{10001, "Goku"},{10002, "Goku"},{10003, "Vegeta"},{10005, "Krillin"},{10006, "Picolo"},{10015, "Frieza(Sơ)"},{10016, "Frieza(Cuối)"}};
--===================--英雄殿堂--====================
local table_4 = {{10001, "Goku"},{10002, "Goku"},{10005, "Krillin"},{10006, "Picolo"},{10008, "Tien Shinhan"},{10015, "Frieza(Sơ)"},{10021, "Ginyu"},
{10026, "Cell"},{10016, "Frieza(Cuối)"},{10032, "Gohan Siêu Cấp"},{10022, "Frieza Vàng"},{10031, "Ma Vegeta"},{10027, "Trunks"}};
--===================--联盟商店--====================
local table_5 = {{10029, "Buu"},{10032, "Gohan Siêu Cấp"}};
--===================--7天活动--====================
local table_6 = {{10007, "Siêu Goku"}};
--===================--竞技场--====================
local table_7 = {{10030, "Android Số 18"}};
--===================--敬请期待--====================
local table_8 = {{10033, "Siêu Goku 3"}, {10036, "Satan"}};
--===================--运营活动--====================
local table_9 = {{10010, "Kame"},{10003, "Vegeta"},{10027, "Trunks"},{10029, "Buu"},{10035, "Hắc Goku"},{10037, "Cell Junior(Lam)"},{10038, "Cell Junior(Lục)"},
{10039, "Buu Ác"},{10034, "Gotenks"},{10040,"Gogeta"},{10041,"Beerus"},{10042,"GT Goku"},{10043,"GT Trunks"},{10044,"Siêu Goku 4"},{10052,"Goku Xanh"},{10053,"Broly"},{10054,"Whis"},{10055,"Babidi"}};
--===================--战斗关卡11~15--====================
local table_10 = {{10006, "Picolo"}};
--===================--战斗关卡16~20--====================
local table_11 = {{10015, "Frieza(Sơ)"}};
--===================--世界boss商店--====================
local table_12 = {{10003, "Vegeta"},{10006, "Picolo"},{10015, "Frieza(Sơ)"},{10016, "Frieza(Cuối)"}};
--===================--跨服竞技商店--===================
local table_13 = {{10027, "Trunks"}};

local curHeroId = -1;
local curHeroRealNum = -1;
local curHeroNeedNum = -1;
local curItemId = -1; --碎片id

local tips = nil;

local topY = -1;
local bottomY = -1;
local distanceY = -1;

local dataList = nil;
local btnList = nil;
local itemNum = 4
local isShowFriendBtn = 1;

function init()
	local thisLayout = this:getLayout();
	btnList = {};
	for i = 0, itemNum do
		btnList[i] = {};
		btnList[i]["btn"] = _G.CTypeCast:findButton(thisLayout, "btn_"..(i + 1));
		btnList[i]["btnText"] = _G.CTypeCast:findText(thisLayout, "btnText_"..(i + 1));
	end
	
	tips = _G.CTypeCast:findText(thisLayout, "tips");
	tips:setVisible(false);

	tujian_tips_txt = _G.CTypeCast:findText(thisLayout, "tips");
	tujian_tips_txt:setString(_G.TextManager():getText("tujian_tips"))
	
	if topY == -1 or bottomY == -1 or distanceY == -1 then
		topY = btnList[0]["btn"]:getPosition().y;
		bottomY = btnList[itemNum]["btn"]:getPosition().y;
		distanceY = btnList[itemNum]["btn"]:getContentSize().height;
		bottomY = bottomY - distanceY;
--		distanceY = _G.math.abs(topY - bottomY) / 4;
	end
	
	--特殊处理一下table_1 table_1_2
	local table_1_s = {};
	for i = 1, #table_1 do
		table_1_s[i] = table_1[i];
	end
	for i = 1, #table_1_2 do
		table_1_s[#table_1 + i] = table_1_2[i];
	end
	
	local code = 0;
	dataList = {};
	
	code = 0;--扭蛋
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujian_niudan");
	dataList[code]["heroTable"] = table_1_s;
	dataList[code]["uiName"] = "bianqiang_niudan";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = nil;
	dataList[code]["tipsContent"] = "";
	
	code = 1;--战斗关卡6~10
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujian_gq_6_10");
	dataList[code]["heroTable"] = table_2;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_guanqia_page;
	dataList[code]["tipsContent"] = "";
	
	code = 2;--战斗关卡11~15
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujian_gq_11_15");
	dataList[code]["heroTable"] = table_10;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_guanqia_page;
	dataList[code]["tipsContent"] = "";
	
	code = 3;--战斗关卡16~20
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujian_gq_16_20");
	dataList[code]["heroTable"] = table_11;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_guanqia_page;
	dataList[code]["tipsContent"] = "";
	
	code = 4;--世界boss
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujain_sjboss");
	dataList[code]["heroTable"] = table_12;
	dataList[code]["uiName"] = "";--"fuben_shijieboss";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_shijieboss;
	dataList[code]["tipsContent"] = "";
	
	code = 5;--英雄殿堂
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujain_yxdt");
	dataList[code]["heroTable"] = table_4;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_yingxiong_diantang;
	dataList[code]["tipsContent"] = "";
	
	code = 6;--跨服竞技商店
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujain_kfjjsd");
	dataList[code]["heroTable"] = table_13;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_kfjjshangdian;
	dataList[code]["tipsContent"] = "";
	
	code = 7;--巴比迪飞船
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujain_bbdfc");
	dataList[code]["heroTable"] = table_3;
	dataList[code]["uiName"] = "fuben_babidifeichuan";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = nil;
	dataList[code]["tipsContent"] = "";
	
	code = 8;--联盟商店
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("tujain_lmsd");
	dataList[code]["heroTable"] = table_5;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_gonghui_shangdian;
	dataList[code]["tipsContent"] = _G.TextManager():getText("tujian_unionObtain");
	
	code = 9;--竞技场
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = "";--"竞技场";
	dataList[code]["heroTable"] = table_7;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = nil;--onClick_jingjichang;
	dataList[code]["tipsContent"] = _G.TextManager():getText("tujian_topTenObtain");
	
	code = 10;--7天活动
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = "";
	dataList[code]["heroTable"] = table_6;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = nil;
	dataList[code]["tipsContent"] = _G.TextManager():getText("tujian_7dayObtain");
	
	code = 11;--运营活动
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = "";
	dataList[code]["heroTable"] = table_9;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = nil;
	dataList[code]["tipsContent"] = _G.TextManager():getText("tujian_activityObtain");
	
	code = 12;--敬请期待
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = "";
	dataList[code]["heroTable"] = table_8;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = nil;
	dataList[code]["tipsContent"] = _G.TextManager():getText("tujian_expect");
	
	code = 13;--向好友索取
	dataList[code] = {};
	dataList[code]["btn"] = false;
	dataList[code]["btnName"] = _G.TextManager():getText("shuru18");
	dataList[code]["heroTable"] = -1;
	dataList[code]["uiName"] = "";
	dataList[code]["onJudgeFunc"] = nil;
	dataList[code]["onClickFunc"] = onClick_friendsys_suoqupiece;
	dataList[code]["tipsContent"] = _G.TextManager():getText("shuru19");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3, _arg4)
	if _ue == _G.UE_SHOW then
		_G.print("---huodetujin--onLuaEvent---_arg0, _arg1, _arg2, _arg3, _arg4----",_arg0, _arg1, _arg2, _arg3, _arg4)
		curHeroId = _G.tonumber(_arg0);
		curHeroRealNum = _G.tonumber(_arg1);
		curHeroNeedNum = _G.tonumber(_arg2);
		curItemId = _G.tonumber(_arg3);
		isShowFriendBtn = _G.tonumber(_arg4);
		initData();
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("----------->name:"..name);
--[[	
	for i = 0, #dataList do
		if dataList[i]["btn"]:getName() == name then
			_G.print("----------> uiName:"..dataList[i]["uiName"]);
			if dataList[i]["uiName"] ~= "" then
				_G.UIManager():FireEvent(_G.UE_SHOW, dataList[i]["uiName"]);
				_G.UIManager():getUIViewByName( dataList[i]["uiName"]):setUserString("SrcUIName", "yingxiong_tujian");
			elseif dataList[i]["onClickFunc"] ~= nil then
				dataList[i]["onClickFunc"]();
			end
			this:close();
			break;
		end
	end
--]]	
	for i = 0, #btnList do
		if btnList[i]["btn"]:getName() == name then
			local dataListItem = btnList[i]["dataListIndexItem"];
			_G.print("----------> uiName:"..dataListItem["uiName"]);
			if dataListItem["uiName"] ~= "" then
				_G.UIManager():FireEvent(_G.UE_SHOW, dataListItem["uiName"]);
				_G.UIManager():getUIViewByName(dataListItem["uiName"]):setUserString("SrcUIName", "yingxiong_tujian");
			elseif dataListItem["onClickFunc"] ~= nil then
				local index = dataListItem["index"];
				dataListItem["onClickFunc"](index);
			end
			this:close();
			break;
		end
	end
	
	if name == "btn_back" then
		this:close();
	end
	
end

function initData()
	
--	btnList
	for i = 0, #btnList do
		btnList[i]["btn"]:setVisible(false);
		btnList[i]["dataListIndexItem"] = nil;
	end
	
	tips:setVisible(false);
	
	local tipsContent = "";
	local isShowTips = false;
	
	local btnShowNum = 0;
	for i = 0, #dataList do
		local _table = dataList[i]["heroTable"];
		dataList[i]["index"] = i;
		if _table == -1 then
			if btnShowNum <= #btnList and isShowFriendBtn == 1 then
				btnList[btnShowNum]["dataListIndexItem"] = dataList[i];
				btnList[btnShowNum]["btn"]:setVisible(true);
				btnList[btnShowNum]["btnText"]:setString(dataList[i]["btnName"]);
				btnShowNum = btnShowNum + 1;
			end
		else
			for j = 1, #_table do
				--比对id
				if _table[j][1] == curHeroId then
					--判断符合条件后,是否需要占用按钮
					if dataList[i]["uiName"] ~= "" or dataList[i]["onClickFunc"] ~= nil then
						--需要按钮,再判断是否达到显示按钮的条件
						local isShowBtn = true;
						if dataList[i]["onJudgeFunc"] ~= nil then
							isShowBtn = dataList[i]["onJudgeFunc"]();
						end
						
						if isShowBtn == true then
							if btnShowNum <= #btnList then
								btnList[btnShowNum]["dataListIndexItem"] = dataList[i];
								btnList[btnShowNum]["btn"]:setVisible(true);
								btnList[btnShowNum]["btnText"]:setString(dataList[i]["btnName"]);
								btnShowNum = btnShowNum + 1;
							else
								_G.print("---->  button not enough");
							end
						else
							isShowTips = true;
							tipsContent = dataList[i]["tipsContent"];
						end
					else
						isShowTips = true;
						tipsContent = dataList[i]["tipsContent"];
					end
					break;
				end
			end
		end
	end
	
	if btnShowNum > 0 then
		local size = #dataList + 1;
		local interval = (_G.math.abs(topY - bottomY) - (btnShowNum * distanceY)) / (btnShowNum + 1);
		local count = 1;
	--	_G.print("--->topY:"..topY.." bottomY:"..bottomY.." btnShowNum:"..btnShowNum.." distanceY:"..distanceY.." interval:"..interval);
		
		for i = 0, #btnList do
			local btn = btnList[i]["btn"];
			if btn:isVisible() == true then
				local pos = btn:getPosition();
				pos.y = topY - (count * interval) - ((count - 1) * distanceY);
				btn:setPositionXY(pos.x, pos.y);
				count = count + 1;
			end
		end
	else
		--无按钮显示,检测tips
		if isShowTips == true then
			tips:setVisible(true);
			tips:setString(tipsContent);
		end
	end
end

--=======================================================================

--关卡跳转
function onClick_guanqia_page(_tableIndex)
	local normalRaidListSize = _G.GuanKaLevelTable():getNormalRaidListSize();
	if(normalRaidListSize > 0) then --至少打了一关
		local destLevelId = _G.common_openNextLevel_judge(0, normalRaidListSize);  --0：普通 1：精英
		_G.GuanKaLevelTable():setCurLevelId(destLevelId);
	else 
		local destLevelId 	= 2000;  --first levle’s id
		local levelData = _G.GuanKaLevelTable():getItemById(destLevelId);
		levelData.isOpen = 1;
		_G.GuanKaLevelTable():setCurLevelId(destLevelId);
		--_G.GuanKaLevelTable():setCurNormalRaidId(destLevelId);
		_G.print("set setCurLevelId " .. destLevelId);
	end
	
	local size = _G.GuanKaLevelTable():getNormalRaidListSize();
	local curOpenChapter = _G.math.ceil((size + 1)/10);
	_G.print("-------->size:"..size);
	_G.print("-------->curOpenChapter:"..curOpenChapter);
	
	_G.GuanKaLevelTable():setLevelStatus(_G.GuanKaLevelTable().LS_NORMAL);
	_G.UIManager():getUIViewByName("guanqia_page"):setUserString("SrcUIName", "yingxiong_tujian");
	
	local tempData = {5, 10, 15, 0, 0, 0, 0, 0, 0, 0};
	local targetIndex = tempData[_G.tonumber(_tableIndex)];--拿到第 targetIndex + 1 章
	_G.print("-------->targetIndex:"..targetIndex);
	--呃,还要先判断能不能跳,否则弹提示
	if (curOpenChapter - 1) < targetIndex then
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tujain_notOpenGq"), "", "", "tanchukuang");
		return;
	end
	
	_G.UIManager():FireEvent1f(_G.UE_SHOW, targetIndex, "guanqia_page");
end

--联盟商店跳转
function onClick_gonghui_shangdian(_tableIndex)
--	local haloLv = _G.UserManager():getHaloLv();
	local unionId = _G.UserManager():getUnionId();
	_G.print("---->unionId:"..unionId);
	if unionId ~= 0 then
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 4,"zhujiemian_shangdian");
	else
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tujain_notJoinUnion"), "", "", "tanchukuang");
	end
end

--竞技场跳转
function onClick_jingjichang(_tableIndex)
	local lv = _G.UserManager():getLevel();
	if lv >= _G.SYS_OPENLV_ARENA then
		_G.UIManager():getUIViewByName("zhujiemian_wudaohui"):setUserString("SrcUIName", this:getName());
		_G.UIManager():FireEvent(_G.UE_SHOW,  "zhujiemian_wudaohui");	
	else
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tujain_lvTips_1").._G.SYS_OPENLV_ARENA.._G.TextManager():getText("tujain_lvTips_2"), "", "", "tanchukuang");
	end
end

--世界boss
function onClick_shijieboss(_tableIndex)
	local lv = _G.UserManager():getLevel();
	if lv >= _G.SYS_OPENLV_WORLD then
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 10,"zhujiemian_shangdian");
	else
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tujain_lvTips_1").._G.SYS_OPENLV_WORLD.._G.TextManager():getText("tujain_lvTips_3"), "", "", "tanchukuang");
	end
	
end

--跨服竞技商店
function onClick_kfjjshangdian(_tableIndex)
	local lv = _G.UserManager():getLevel();
	if lv >= _G.SYS_OPENLV_KING then
		_G.UIManager():FireEvent1f(_G.UE_SHOW, 2, "zhujiemian_shangdian");
	else
		_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("tujain_lvTips_1").._G.SYS_OPENLV_KING.._G.TextManager():getText("tujain_lvTips_4"), "", "", "tanchukuang");
	end

end

--英雄殿堂
function onClick_yingxiong_diantang(_tableIndex)
	_G.UIManager():getUIViewByName("zhujiemian_yingxiong_diantang"):setUserString("SrcUIName", "yingxiong_tujian");
	_G.UIManager():FireEvent1f(_G.UE_SHOW, curHeroId, "zhujiemian_yingxiong_diantang");
end

--向好友索取碎片
function onClick_friendsys_suoqupiece(_tableIndex)
	_G.UIManager():getUIViewByName("friendsys_suoqupiece"):setUserString("SrcUIName", "yingxiong_tujian");
	_G.UIManager():FireEvent3f(_G.UE_SHOW, curItemId, curHeroRealNum, curHeroNeedNum, "friendsys_suoqupiece");
end