-- here to implement global variables and functions
-- global err handle 

JSSGW_LEVELEID					= 100;
GUANQIA_NORMAL_FIRST_LEVELID 	= 2000;
GUANQIA_JINGYING_FIRST_LEVELID 	= 3000;
GUANQIA_NORMAL_FIRST_CHAPTERID  = 200;
GUANQIA_JINGYING_FIRST_CHAPTERID  = 300;
GUANQIA_NORMAL_CHAPTERCOUNT = 100; --200~299 (mo lai 10 chuong cuoi)
GUANQIA_JINGYING_CHAPTERCOUNT = 100; --300~399 (mo lai 10 chuong cuoi)

ROLE_LV_MAX						= 200;--角色最高等级
RUNE_LV_MAX						= 200;--符文精华最高等级

SKXLD_LV_MIX						= 55;--时空巡逻队上阵最低等级
SKXLD_OPEN_LV_MIX						= 55;--时空巡逻队开放等级等级
WORLDMACTH_PARTNER_MAX	= 9	--全国锦标赛最大的伙伴数量
WORLDMACTH_TEAM_MAX	= 4	--全国锦标赛最大的上阵数量
WORLDMACTH_TEAM_COUNT	= 3	--全国锦标赛阵容数量

WORLDMACTH_QIANGMODE = 1  --锦标赛强ban, 小图标：禁
WORLDMACTH_INCMODE = 2  --锦标赛增强模式, 小图标：强
WORLDMACTH_PICKMODE = 3  --锦标赛pick, 小图标：原
--发送cmd
function sendC2SCmd(cmdStr)
	CPacketManager:sendC2SCmd(cmdStr);
end

--自定义打印
function Print(_content)
	SuperTools():debug(_content);
end

--基本类型转换
function atob(_value) return SuperTools():atob(_value) end
function itob(_value) return SuperTools():itob(_value) end
function btoi(_value) return SuperTools():btoi(_value) end
function btoa(_value) return SuperTools():btoa(_value) end
function itoa(_value) return SuperTools():itoa(_value) end
function ftoa(_value) return SuperTools():ftoa(_value) end
function lltoa(_value) return SuperTools():lltoa(_value) end
function atoi(_value) return SuperTools():atoi(_value) end
function atof(_value) return SuperTools():atof(_value) end
function ftoi(_value) return SuperTools():ftoi(_value) end

--===================================类句柄注册===================================
local MyTimerPtr = nil;--定时器
function MyTimer()
	if MyTimerPtr == nil then
		MyTimerPtr = CMyTimer:GetInstance();
	end
	return MyTimerPtr;
end 

local SuperToolsPtr = nil;--工具类
function SuperTools()
	if SuperToolsPtr == nil then
		SuperToolsPtr = CSuperTools:GetInstance();
	end
	return SuperToolsPtr;
end 

local SuperActionManagerPtr = nil;--动作类
function SuperActionManager()
	if SuperActionManagerPtr == nil then
		SuperActionManagerPtr = CSuperActionManager:GetInstance();
	end
	return SuperActionManagerPtr;
end 

local CThirdPlatformManagerPtr = nil;--第三方平台
function ThirdPlatformManager()
	if CThirdPlatformManagerPtr == nil then
		CThirdPlatformManagerPtr = CThirdPlatformManager:GetInstance();
	end
	return CThirdPlatformManagerPtr;
end 

local CUIManagerPtr = nil;--ui管理
function UIManager()
	if CUIManagerPtr == nil then
		CUIManagerPtr = CUIManager:GetInstance();
	end
	return CUIManagerPtr;
end 

local CProtocolManagerPtr = nil;--协议管理
function ProtocolManager()
	if CProtocolManagerPtr == nil then
		CProtocolManagerPtr = CProtocolManager:GetInstance();
	end
	return CProtocolManagerPtr;
end 

local CMsgBoxPtr = nil;--消息提示框
function MsgBox()
	if CMsgBoxPtr == nil then
		CMsgBoxPtr = CMsgBox:GetInstance();
	end
	return CMsgBoxPtr;
end 

local CGameMachinePtr = nil; --战斗管理类
function GameMachine()
	-- body
	if CGameMachinePtr == nil then
		CGameMachinePtr = CGameMachine:GetInstance();
	end
	return CGameMachinePtr;
end

local CScriptManagerPtr = nil;
function ScriptManager()
	-- body
	if CScriptManagerPtr == nil then
		CScriptManagerPtr = CScriptManager:GetInstance();
	end
	return CScriptManagerPtr;
end

local CSkillTablePtr = nil;
function SkillTable()
	-- body
	if CSkillTablePtr == nil then
		CSkillTablePtr = CSkillTable:GetInstance();
	end
	return CSkillTablePtr;
end

local CUnionHaloTablePtr = nil;
function UnionHaloTable()
	-- body
	if CUnionHaloTablePtr == nil then
		CUnionHaloTablePtr = CUnionHaloTable:GetInstance();
	end
	return CUnionHaloTablePtr;
end

local CHeroManagerPtr = nil;
function HeroManager()
	-- body
	if CHeroManagerPtr == nil then
		CHeroManagerPtr = CHeroManager:GetInstance();
	end
	return CHeroManagerPtr;
end

local CPacketManagerPtr = nil;
function PacketManager()
	-- body
	if CPacketManagerPtr == nil then
		CPacketManagerPtr = CPacketManager:GetInstance();
	end
	return CPacketManagerPtr;
end

local CBagManagerPtr = nil;
function BagManager()
	-- body
	if CBagManagerPtr == nil then
		CBagManagerPtr = CBagManager:GetInstance();
	end
	return CBagManagerPtr;
end

local CAudioManagerPtr = nil;
function AudioManager()
	-- body
	if CAudioManagerPtr == nil then
		CAudioManagerPtr = CAudioManager:GetInstance();
	end
	return CAudioManagerPtr;
end

local CGameStateManagerPtr = nil;
function GameStateManager()
	-- body
	if CGameStateManagerPtr == nil then
		CGameStateManagerPtr = CGameStateManager:GetInstance();
	end
	return CGameStateManagerPtr;
end

local CConfigManagerPtr = nil;
function ConfigManager()
	-- body
	if CConfigManagerPtr == nil then
		CConfigManagerPtr = CConfigManager:GetInstance();
	end
	return CConfigManagerPtr;
end

local CTextManagerPtr = nil;
function TextManager()
	-- body
	if CTextManagerPtr == nil then
		CTextManagerPtr = CTextManager:GetInstance();
	end
	return CTextManagerPtr;
end

local CGuideSystemManagerPtr = nil;
function GuideSystemManager()

	if CGuideSystemManagerPtr == nil then
		CGuideSystemManagerPtr = CGuideSystemManager:GetInstance();
	end
	return CGuideSystemManagerPtr;
end

local CGuideManagerPtr = nil;
function GuideManager()

	if CGuideManagerPtr == nil then
		CGuideManagerPtr = CGuideManager:GetInstance();
	end
	return CGuideManagerPtr;
end

local CGuideSManagerPtr = nil;
function GuideSManager()

	if CGuideSManagerPtr == nil then
		CGuideSManagerPtr = CGuideSManager:GetInstance();
	end
	return CGuideSManagerPtr;
end

local CFriendManagerPtr = nil;
function FriendManager()

	if CFriendManagerPtr == nil then
		CFriendManagerPtr = CFriendManager:GetInstance();
	end
	return CFriendManagerPtr;
end
local CWorldTeamManagerPtr = nil;
function WorldTeamManager()

	if CWorldTeamManagerPtr == nil then
		CWorldTeamManagerPtr = CWorldTeamManager:GetInstance();
	end
	return CWorldTeamManagerPtr;
end
--==========================================表==================================================
local CVipTablePtr = nil;
function VipTable()
	-- body
	if CVipTablePtr == nil then
		CVipTablePtr = CVipTable:GetInstance();
	end
	return CVipTablePtr;
end

local CGuanKaSceneTablePtr = nil;
function GuanKaSceneTable()
	-- body
	if CGuanKaSceneTablePtr == nil then
		CGuanKaSceneTablePtr = CGuanKaSceneTable:GetInstance();
	end
	return CGuanKaSceneTablePtr;
end

local CGuanKaChapterTablePtr = nil;
function GuanKaChapterTable()
	-- body
	if CGuanKaChapterTablePtr == nil then
		CGuanKaChapterTablePtr = CGuanKaChapterTable:GetInstance();
	end
	return CGuanKaChapterTablePtr;
end

local CGuanKaLevelTablePtr = nil;
function GuanKaLevelTable()
	-- body
	if CGuanKaLevelTablePtr == nil then
		CGuanKaLevelTablePtr = CGuanKaLevelTable:GetInstance();
	end
	return CGuanKaLevelTablePtr;
end

local CResourcesPathPtr = nil;
function ResourcesPath()
	-- body
	if CResourcesPathPtr == nil then
		CResourcesPathPtr = CResourcesPath:GetInstance();
	end
	return CResourcesPathPtr;
end

local CUserManagerPtr = nil;
function UserManager()
	--body
	if CUserManagerPtr == nil then
		CUserManagerPtr = CUserManager:GetInstance();
	end
	return CUserManagerPtr;
end

local CHeroTablePtr = nil;
function HeroTable()
	--body
	if CHeroTablePtr == nil then
		CHeroTablePtr = CHeroTable:GetInstance();
	end
	return CHeroTablePtr;
end

local CMonsterTablePtr = nil;
function MonsterTable()
	-- body
	if CMonsterTablePtr == nil then
		CMonsterTablePtr = CMonsterTable:GetInstance();
	end
	return CMonsterTablePtr;
end

local CEquipTablePtr = nil;
function EquipTable()
	--body
	if CEquipTablePtr == nil then
		CEquipTablePtr = CEquipTable:GetInstance();
	end
	return CEquipTablePtr;
end

local CItemTablePtr = nil;
function ItemTable()
	--body
	if CItemTablePtr == nil then 
		CItemTablePtr = CItemTable:GetInstance();
	end
	return CItemTablePtr;
end

local CTeamManagerPtr = nil;
function TeamManager()
	--body
	if CTeamManagerPtr == nil then
		CTeamManagerPtr = CTeamManager:GetInstance();
	end
	return CTeamManagerPtr;
end

local CTaskTablePtr = nil;
function TaskTable()
	-- body
	if CTaskTablePtr == nil then
		CTaskTablePtr = CTaskTable:GetInstance();
	end
	return CTaskTablePtr;
end

local CPlotTaskTablePtr = nil;
function PlotTaskTable()
	-- body
	if CPlotTaskTablePtr == nil then
		CPlotTaskTablePtr = CPlotTaskTable:GetInstance();
	end
	return CPlotTaskTablePtr;
end

local CShopManagerPtr = nil;
function ShopManager()
	-- body
	if CShopManagerPtr == nil then
		CShopManagerPtr = CShopManager:GetInstance();
	end
	return CShopManagerPtr;
end

local CStarUpCostTablePtr = nil;
function StarUpCostTable()
	-- body
	if CStarUpCostTablePtr == nil then
		CStarUpCostTablePtr = CStarUpCostTable:GetInstance();
	end
	return CStarUpCostTablePtr;
end

local CChatManagerPtr = nil;
function ChatManager()
	if CChatManagerPtr == nil then
		CChatManagerPtr = CChatManager:GetInstance();
	end
	return CChatManagerPtr;
end

local CEquipSuitTablePtr = nil;
function EquipSuitTable()
	-- body
	if CEquipSuitTablePtr == nil then
		CEquipSuitTablePtr = CEquipSuitTable:GetInstance();
	end
	return CEquipSuitTablePtr;
end

local CRuneExpTablePtr = nil;
function RuneExpTable()
	-- body
	if CRuneExpTablePtr == nil then
		CRuneExpTablePtr = CRuneExpTable:GetInstance();
	end
	return CRuneExpTablePtr;
end

local CExpTablePtr = nil;
function ExpTable()
	-- body
	if CExpTablePtr == nil then
		CExpTablePtr = CExpTable:GetInstance();
	end
	return CExpTablePtr;
end

local CBufferTablePtr = nil;
function BufferTable()
	-- body
	if CBufferTablePtr == nil then
		CBufferTablePtr = CBufferTable:GetInstance();
	end
	return CBufferTablePtr;
end

local CRebirthTablePtr = nil;
function RebirthTable()
	-- body
	if CRebirthTablePtr == nil then
		CRebirthTablePtr = CRebirthTable:GetInstance();
	end
	return CRebirthTablePtr;
end

local CStrengthenCostTablePtr = nil;
function StrengthenCostTable()
	
	if CStrengthenCostTablePtr == nil then 
		CStrengthenCostTablePtr = CStrengthenCostTable:GetInstance();
	end
	return CStrengthenCostTablePtr;
end

local CPartnerTablePtr = nil;
function PartnerTable()
	
	if CPartnerTablePtr == nil then 
		CPartnerTablePtr = CPartnerTable:GetInstance();
	end
	return CPartnerTablePtr;
end

local CGuideUiTablePtr = nil;
function GuideUiTable()
	
	if CGuideUiTablePtr == nil then 
		CGuideUiTablePtr = CGuideUiTable:GetInstance();
	end
	return CGuideUiTablePtr;
end

local CGuideUiSTablePtr = nil;
function GuideUiSTable()
	
	if CGuideUiSTablePtr == nil then 
		CGuideUiSTablePtr = CGuideUiSTable:GetInstance();
	end
	return CGuideUiSTablePtr;
end

local CFightProfileTablePtr = nil;
function FightProfileTable()
	
	if CFightProfileTablePtr == nil then 
		CFightProfileTablePtr = CFightProfileTable:GetInstance();
	end
	return CFightProfileTablePtr;
end

local CNewGuideDialogTablePtr = nil;
function NewGuideDialogTable()

	if CNewGuideDialogTablePtr == nil then 
		CNewGuideDialogTablePtr = CNewGuideDialogTable:GetInstance();
	end
	return CNewGuideDialogTablePtr;
end

local CConfigDataPtr = nil;
function ConfigData()

	if CConfigDataPtr == nil then 
		CConfigDataPtr = CConfigData:GetInstance();
	end
	return CConfigDataPtr;
end

local CHollowTablePtr = nil;
function HollowTable()
	-- body
	if CHollowTablePtr == nil then
		CHollowTablePtr = CHollowTable:GetInstance();
	end
	return CHollowTablePtr;
end

local CXiulianTablePtr = nil;
function XiulianTable()
	if CXiulianTablePtr == nil then
		CXiulianTablePtr = CXiulianTable:GetInstance();
	end
	return CXiulianTablePtr;
end

local CTrainAdditionTablePtr = nil;
function TrainAdditionTable()
	if(CTrainAdditionTablePtr == nil) then
		CTrainAdditionTablePtr = CTrainAdditionTable:GetInstance();
	end
	return CTrainAdditionTablePtr;
end

local CHeroPalaceTablePtr = nil;
function HeroPalaceTable()
	if (CHeroPalaceTablePtr == nil) then
		CHeroPalaceTablePtr = CHeroPalaceTable:GetInstance();
	end
	return CHeroPalaceTablePtr;
end
local CServantTablePtr = nil;
function ServantTable()
	if(CServantTablePtr == nil) then
		CServantTablePtr = CServantTable:GetInstance();
	end
	return CServantTablePtr;
end


local CServantLevelUpTablePtr = nil;
function ServantLevelUpTable()
	if(CServantLevelUpTablePtr == nil) then
		CServantLevelUpTablePtr = CServantLevelUpTable:GetInstance();
	end
	return CServantLevelUpTablePtr;
end
local CCharacterTablePtr = nil;
function CharacterTable()
	if(CCharacterTablePtr == nil) then
		CCharacterTablePtr = CCharacterTable:GetInstance();
	end
	return CCharacterTablePtr;
end

local CCrystalLvTablePtr = nil;
function CrystalLvTable()
	if(CCrystalLvTablePtr == nil) then
		CCrystalLvTablePtr = CCrystalLvTable:GetInstance();
	end
	return CCrystalLvTablePtr;
end

local CHatchTablePtr = nil;
function HatchTable()
	if(CHatchTablePtr == nil) then
		CHatchTablePtr = CHatchTable:GetInstance();
	end
	return CHatchTablePtr;
end
--==================================================================================================================
--==================================================================================================================

-- 分割函数 str
function split(str,delim)
	local i,j,k
	local t = {}
	k = 1
	while true do
		i,j = string.find(str,delim,k)
		if i == nil then
			table.insert(t,string.sub(str,k))
			return t
		end
		table.insert(t,string.sub(str,k,i - 1))
		k = j + 1
	end
end

-- 分割字符串 转成int型table
function splitToInt(cItemStr, splitChar)
	local tmpTab = split(cItemStr, splitChar);
	for i,v in ipairs(tmpTab) do
		if string.len(tmpTab[i])==0 then
			tmpTab[i] =  0;
		else
			tmpTab[i] = tonumber(tmpTab[i]); -- 装换成number型
		end
	end
	return tmpTab;
end

-- 字符串中替换变量
function replaceStr(str, ...)
	-- body 
	local arg = {...};
	for k,v in pairs(arg) do
		if k ~= "n" then
			print(k,v)
			str = string.gsub(str, "$"..k, v)
		end
	end
	return str;
end

function CreateTimerTask( _widget, _time, _callBack )
	-- body
	if _widget == nil or _time == nil or _callBack == nil then
		_G.print("--- CreateTimerTask Error")
		return
	end

	local action = _G.CUIActionManager:GetInstance():CreateActionTimer(_time);
	action:AddToAction(_widget);
	action:SetCallBack(_callBack);
	action:Start();
end

function ClearTimerTask( _widget)
	-- body
	_G.CUIActionManager:GetInstance():AbortAction(_widget);
end

--获取渠道号
function getUnionId()
	local id = _G.ConfigManager():getUnionId();
	id = _G.tonumber(id);
	return id;
end

--通用开启下一关卡判断，levelFlag 0：普通 1：精英
function common_openNextLevel_judge(_levelFlag, _levelSize)
	local lastLevelId = 0;
	
	if(_levelSize == nil) then
		return;
	end

	if(_levelFlag == 0) then --普通关卡
		lastLevelId = _G.GuanKaLevelTable():getFinishedNormalRaidByIndex(_levelSize -1);
	elseif(_levelFlag == 1) then --精英关卡
		lastLevelId = _G.GuanKaLevelTable():getFinishedSecondRaidByIndex(_levelSize -1);
	end

	local levelData = _G.GuanKaLevelTable():getItemById(lastLevelId);
	local nextLevelId = levelData.nextId;

	if(nextLevelId == 0) then --副本打完
		nextLevelId = lastLevelId;
		if(_levelFlag == 0) then
			_G.GuanKaLevelTable():setCurNormalRaidId(nextLevelId);
		elseif(_levelFlag == 1) then
			_G.GuanKaLevelTable():setCurSecondRaidId(nextLevelId);
		end
		return nextLevelId;
	end

	local nextLevelData = _G.GuanKaLevelTable():getItemById(nextLevelId);
	if(nextLevelData == nil) then   --副本没打完，但是下一关数据为空，处理同上
		nextLevelId = lastLevelId;
		if(_levelFlag == 0) then
			_G.GuanKaLevelTable():setCurNormalRaidId(nextLevelId);
		elseif(_levelFlag == 1) then
			_G.GuanKaLevelTable():setCurSecondRaidId(nextLevelId);
		end
		return nextLevelId;
	end

	--副本没打完，并且下一关数据存在	
	--根据 前置关、下一关、等级决定“下一关”是哪一关
	--前置关和前一关的区别？
	local nextPreLevelId = nextLevelData.preLevelId;
	local nextPreId 	 = nextLevelData.preId;
	local nplData		 = _G.GuanKaLevelTable():getItemById(nextPreLevelId);
	local npData 		 = _G.GuanKaLevelTable():getItemById(nextPreId);

	if(nplData.isFinished and npData.isFinished) then
		if(nextLevelData.isOpen == 0) then --下一关未开启
			nextLevelData.isOpen = 1;
		end
	else 
		nextLevelId = lastLevelId;
	end
	if(_levelFlag == 0) then
		_G.GuanKaLevelTable():setCurNormalRaidId(nextLevelId);
	elseif(_levelFlag == 1) then
		_G.GuanKaLevelTable():setCurSecondRaidId(nextLevelId);
	end
	return nextLevelId;
end

function common_openJingyingNextLevel_judge(...)
	local defaultLevelId 	= GUANQIA_JINGYING_FIRST_LEVELID;
	_G.print("defaultLevelId:" .. GUANQIA_JINGYING_FIRST_LEVELID);
	local levelData 		= _G.GuanKaLevelTable():getItemById(defaultLevelId);
	local chapterId 		= levelData.chapterId;
	local preLevelId 		= levelData.preLevelId;  --前一关
	local preId 	 		= levelData.preId;		--上一关
	local canOpen 			= true;

	if(preLevelId ~= 0) then
		local preLeveleData = _G.GuanKaLevelTable():getItemById(preLevelId);
		if(preLeveleData.isFinished == false) then
			canOpen = false;
		end
	end

	if(preId ~= 0) then
		local preData = _G.GuanKaLevelTable():getItemById(preId);
		if(preData.isFinished == false) then
			canOpen = false;
		end
	end

	local userLv = _G.UserManager():getLevel();
	_G.print("cur userLv:" .. userLv);
	if(userLv < SYS_OPENLV_BATTLE) then
		canOpen = false;
	end

	local normalGuanSize = _G.GuanKaLevelTable():getNormalRaidListSize();
	if(normalGuanSize < 10) then
		canOpen = false;
	end

	if(canOpen == true) then
		local isOpen = levelData.isOpen;
		if(isOpen == 0) then
			levelData.isOpen = 1;
		end
		_G.print("----------------levelID is not -1");
		return chapterId, defaultLevelId;
	else
		_G.print("----------------levelID is -1");
		return chapterId, -1;
	end
end

function getHeroList()
	
	local teamSize = _G.TeamManager():getMemberNum();
	local isNull = true;
	local str = "";
	 
	for i=0, teamSize -1 do
		local heroId = _G.TeamManager():getHeroIdByIndex(i);
		str = str .. heroId;
		if(i ~= teamSize -1) then
			str = str.. "#";
		end
		if(heroId ~= "") then
			isNull = false;
		end
	end

	_G.print("herolist --  "..str);

	if(isNull == true) then
		_G.print("没有上战英雄");
		return false, str;
	end

	return true, str;
end

--用table创建枚举表
function createEnumTable(tabl, index)
	assert(type(tabl) == "table");
	local enumTable = {};
	local enumTableIndex = index or 0;
	
	for i,v in ipairs(tabl) do 
		enumTable[v] = i + enumTableIndex;
	end
	return enumTable;
end

function common_specialCharReplace( srcStr, charTab )
	-- body
	if srcStr ~= "" then
		for k,v in pairs(charTab) do
			srcStr = string.gsub(srcStr, k, v);
		end
		return srcStr
	end
	return srcStr
end

--设置龙珠星级
function setBallStar(_list, _num)
	for i = 0, #_list do
		if i < _num then
			_list[i]:loadTexture("5005");
			_list[i]:setVisible(true);
		else
			_list[i]:loadTexture("5006");
			_list[i]:setVisible(false);
		end
	end
end

function setBallStar2(_list, _num)
	for i = 1, #_list do
		if i <= _num then
			_list[i]:loadTexture("5005");
		else
			_list[i]:loadTexture("5006");
		end
	end
end

--获取属性内容
--isRune 是否符文 isEssence 是否精华
function attribute_text(value, bagId, foringLv, strengthenLv, isRune, isEssence)	
	local attributeName;
	local attributeValue;
	local str = "";
	local dataTab = _G.split(value,";");
	if dataTab[#dataTab] == "" then 
		_G.table.remove(dataTab);
	end
	
	for i=1,#dataTab do
		attributeName, attributeValue = attribute_str_parse(dataTab[i], bagId, foringLv, strengthenLv, isRune, isEssence);
		
		if attributeName ~= nil and attributeValue ~= nil then 
			str = str .. attributeName .. ":" .. attributeValue ;
			if i < #dataTab then 
				str = str .. "\n";
			end
		end
	end
	
	return str;
end


--获取相应属性名称和数值
function attribute_str_parse(data, bagId, foringLv, strengthenLv, isRune, isEssence )
	local tab = _G.split(data,",");
	
	if isEssence ~= nil then
		if isRune == 1 and isEssence == 1 then
			local temp = tab[2]+0;
			tab[2] = temp + temp*(foringLv-1);          --符文精华加成与等级有关
		end
	end
	
	if tab[1] == "hpmaxadd" then 
		if isRune == 0 then
			local fightdata = _G.ItemTable():getAttributeByLv(bagId, foringLv, strengthenLv, 0);	--装备生命值加成与锻造精炼等级有关
			return _G.TextManager():getText("shengming"), _G.math.floor(fightdata.hpMax);
		else
			return _G.TextManager():getText("shengming"), tab[2];
		end
		
	elseif tab[1] == "attack" then
		if isRune == 0 then
			local fightdata = _G.ItemTable():getAttributeByLv(bagId, foringLv, strengthenLv, 0);     --装备攻击力加成与锻造精炼等级有关
			return _G.TextManager():getText("gongji"), _G.math.floor(fightdata.phyAttack);
		else
			return _G.TextManager():getText("gongji"), tab[2];
		end		
		
	elseif tab[1] == "phyarmor" then
		return _G.TextManager():getText("wulihujia"), tab[2];
	elseif tab[1] == "mgattack" then
		return _G.TextManager():getText("mofaqiangdu"), tab[2];
	elseif tab[1] == "magarmor" then
		return _G.TextManager():getText("mofakangxing"), tab[2];
	elseif tab[1] == "phyignore" then
		return _G.TextManager():getText("wulichuantou"), tab[2];
	elseif tab[1] == "magignore" then
		return _G.TextManager():getText("mofachuantou"), tab[2];
	elseif tab[1] == "critrate" then
		return _G.TextManager():getText("baoji"), tab[2] .. "%";
	elseif tab[1] == "movespeed" then
		return _G.TextManager():getText("yidongsudu"), tab[2];
	elseif tab[1] == "atspeed" then
		return _G.TextManager():getText("gongjisudu"), tab[2];
	elseif tab[1] == "dodrate" then
		return _G.TextManager():getText("shanbi"), tab[2] .. "%";
	elseif tab[1] == "tenacity" then
		return _G.TextManager():getText("renxing"), tab[2] .. "%";
	elseif tab[1] == "hit" then
		return _G.TextManager():getText("mingzhong"), tab[2] .. "%";
	elseif tab[1] == "suckhp" then
		return _G.TextManager():getText("xixue"), tab[2].."%";
	elseif tab[1] == "rebound" then
		return _G.TextManager():getText("fantan"), tab[2].."%";
	elseif tab[1] == "mpadd" then 
		return _G.TextManager():getText("first_energy"), tab[2];
	end 
	
	return nil, nil;
end


--套装加成内容
function equip_suit_text(suitId, bagId)

	local heroEquipIdTab = {};   --英雄已装备的装备Id
	local suitStr = "";
	if suitId > 0 then 
		local equipSuit = _G.EquipSuitTable():getItemById(suitId);
		if equipSuit ~= nil then 
			
			local isInHero = false; --是否有英雄穿了
			local item = _G.BagManager():getItemByBagId(bagId);
			
			if item ~= nil then 
				local heroId = item.heroIdStr;
				if heroId ~= "" then 
					isInHero = true;	
					local controlHero = _G.HeroManager():getHeroFromCallMap(heroId);
					local heroSt = controlHero:getProperty();
					local size = heroSt:getHeroEquipVecSize();
					
					--获取英雄所穿的所有装备
					for i=0, size-1 do
						local heroEquip = heroSt:getHeroEquip(i);
						local equipId = heroEquip.mEquipId;
					
						if equipId ~= "" then 
							local item = _G.BagManager():getItemByBagId(equipId);
							local itemBase = item.baseData;
							local itemId = itemBase.id;
					
							_G.table.insert(heroEquipIdTab, itemId);
						end
					end
				end
			end 
			
			local name = equipSuit.name;
			local desc = equipSuit.effectDesc;
			
			local index = 0; --套件数
			local equipedIndex = 0; --已穿套件数
			local size = _G.ItemTable():getEquipSuitSize();
			
			for i=0, size-1 do
				local itemBase = _G.ItemTable():getEquipSuitIndex(i);
				if itemBase.suitId == suitId then 
					index = index + 1;
					local name = itemBase.name;
					local col = "#FFFFFF";
					if isInHero == true then 
						local itemId = itemBase.id;
						
						for j=1, #heroEquipIdTab do
							if heroEquipIdTab[j] == itemId then 
							
								col = "#00FF00";
								equipedIndex = equipedIndex + 1;
								break;
							end
						end
					end
					--套装的各装备名字
					if index % 2 == 0 then 
						suitStr = suitStr .. col .. name .. "\n";
					else
						suitStr = suitStr .. col .. name .. "         ";
					end
				end
			end
			
			--套装属性格式： 2件：攻击+30%,吸血+15%,物理穿透+30#2#3件：生命+30%,物理穿透+30#3#
			local dataTab = _G.split(desc,"#");
			local str = "";
			for i=1, #dataTab-1 do				
				if i%2 == 1 then --第一个为加成属性 第二个为触发件数
					local col = "#FFFFFF";
					if _G.tonumber(dataTab[i+1]) <= equipedIndex then
						col = "#00FF00";
					end
					str = str .. col .. dataTab[i];
				end
			end
			
			_G.print(str);
			suitStr = suitStr .. "\n" .. str;
		end
	else --无套装
		local col = "#FFFFFF";
		suitStr = col .. _G.TextManager():getText("no_suit");
	end
	
	return suitStr;
end


-- 根据品阶返回对应品阶框
function getPinjieColor(pinjie)
	-- body
	local frameIcon = itemKuangMap[1];
	local startLv = pinjie
	frameIcon = itemKuangMap[startLv]
	if frameIcon == nil then
		frameIcon = itemKuangMap[1];
	end
	return frameIcon;
end

-- 返回物品品质框
function getItemFrame(itemBase)
	-- body
	local frameIcon = 5260;
	local startLv = itemBase.startLv -- 装备品阶
	frameIcon = itemKuangMap[startLv]
	if frameIcon == nil then
		--this:showLog("--- startLv:"..startLv)
		frameIcon = 5260
	end
	return frameIcon
end

-- 精练等级
function equip_name_strengthen(name,lv)
	if lv > 0 then 
		if lv > 10 then 
			lv = 10;
		end
		name = name.."#5ff1ff+"..lv
	end 
	
	return name;
end

function split(str,delim)
	local i,j,k
	local t = {}
	k = 1
	while true do
		i,j = string.find(str,delim,k)
		if i == nil then
			table.insert(t,string.sub(str,k))
			return t
		end
		table.insert(t,string.sub(str,k,i - 1))
		k = j + 1
	end
end

-- 根据品阶返回对应底框
function getPinjieBackground(pinjie)
	-- body
	local bgIcon = itemBackgroundMap[1];
	local startLv = pinjie
	bgIcon = itemBackgroundMap[startLv]
	if bgIcon == nil then
		bgIcon = itemBackgroundMap[1];
	end
	return bgIcon
end

--装备属性显示 用于属性为多个控件的
function equip_attribute_show(_table, value, bagId, foringLv, strengthenLv)	
	local attributeName;
	local attributeValue;
	
	local dataTab = _G.split(value,";");
	if dataTab[#dataTab] == "" then 
		_G.table.remove(dataTab);
	end
	
	if #_table < #dataTab then 
		_G.print("---error !!!!!!!!!!!! attribute string is too long");
		return
	end
	for i=1,#dataTab do
		attributeName, attributeValue = _G.attribute_str_parse(dataTab[i], bagId, foringLv, strengthenLv, 0, nil);
		
		if attributeName ~= nil and attributeValue ~= nil then 
			local name = _G.CTypeCast:findText(_table[i], "attributeName");
			local value = _G.CTypeCast:findText(_table[i], "value");
			if name ~= nil then
				name:setText(attributeName);
			else
				_G.print("equip_attribute_show error, findText attributeName is nil !");
			end

			if value ~= nil then
				value:setText(attributeValue);
			else
				_G.print("equip_attribute_show error, findText value is nil !");
			end
			_table[i]:setVisible(true);
		end
	end
	for i=#dataTab+1, #_table do
		_table[i]:setVisible(false);
	end
end

--获取装备英雄强化费用
function getStrengthCost(starLv, strengthenLv)
	local data = StrengthenCostTable():getStrengthenCostData(starLv, strengthenLv + 1);
	return data;
end


function common_fightPower_calculate()
	--balabala
	local totalFightPower = 0;
	local fighterSize =  _G.TeamManager():getMemberNum();
	_G.print("teamHero num:" .. fighterSize);
	for i=1,fighterSize do
		local fighterId = _G.TeamManager():getHeroIdByIndex(i-1);
		if(fighterId ~= "") then
			local controlHero  = _G.HeroManager():getHeroFromCallMap(fighterId);
			if(controlHero ~= nil) then
				local hasAddFightData = controlHero:getFightDataForView(true);
				local fightPower = hasAddFightData.fightPower;
				_G.print("hero No." .. i .. " fightPower:" .. fightPower);
				totalFightPower = totalFightPower + fightPower;
			end
		end
	end
	return totalFightPower;

	
end

-- 数字长度控制
function num_length_ctrl(num)
	-- body
	local numStr = ""..num
	local length = _G.string.len(numStr) 
	if length >= 5 then
		local text = "";
		if length >= 5 and length < 9 then -- 万
			numStr =  _G.string.sub(numStr, 1, length - 4);
			text = _G.TextManager():getText("ten_thousand")
		
		elseif length >= 9 then -- 亿
			if _G.TextManager():getText("num_style") == "k" then
				return _G.string.sub(numStr, 1, length - 6) .. "M";
			end
			local numStr_yi =  _G.string.sub(numStr, 1, length - 8);
			local text_yi = _G.TextManager():getText("billion")
			local numStr_wan = _G.string.sub(numStr, length - 7, length - 4);
			numStr_wan = _G.tonumber(numStr_wan);
			local text_wan = _G.TextManager():getText("ten_thousand")
			numStr = numStr_yi .. text_yi .. numStr_wan .. text_wan;
			return numStr;
		end
		numStr = numStr..text
	end

	return numStr
end

--英雄升阶吞噬经验计算公式
--local expFormula_HeroUpgradeClass_Table = nil;
function expFormula_HeroUpgradeClass(_star, _strengtrhenLv)
--	return (1+_strengtrhenLv)*100*(5^(_star-3));
--  4.7^(星级5-3)*阶数^2+(星级+20)*阶数+45*3^(星级-3)
--	return (4.7^(_star-3))*(_strengtrhenLv^2)+(_star+20)*_strengtrhenLv+45*(3^(_star-3));
--	expFromula_Table();
--	return expFormula_HeroUpgradeClass_Table[_star][_strengtrhenLv+1];
	_G.print("----->_star:".._star.."   _strengtrhenLv:".._strengtrhenLv);
	local data = StrengthenCostTable():getStrengthenCostData(_star, _strengtrhenLv);
	return data.worthExp;
end
--[[
function expFromula_Table()
	if expFormula_HeroUpgradeClass_Table == nil then
		expFormula_HeroUpgradeClass_Table = {};
		expFormula_HeroUpgradeClass_Table[3] = {100,250,401,553,860,1171,1486,1805,2128,2620,3121,3631,4150,4678,5396,6130,6880,7646,8428,9428,10475};
		expFormula_HeroUpgradeClass_Table[4] = {500,801,1106,1571,2045,2691,3353,4031,4901,5796,6903,8046,9225,10657,12208,14053,15974,17973,20313,22750,25572};
		expFormula_HeroUpgradeClass_Table[5] = {2500,2985,3765,4734,5910,7314,8970,10905,12973,15697,18594,21927,25743,30286,35648,41737,48626,55968,64210,73908,84274};
		expFormula_HeroUpgradeClass_Table[6] = {12500,13886,15860,18161,21225,24891,29719,35305,42376,51121,61548,73885,88374,106441,128085,153097,181832,213832,251087,292271,339685};
		expFormula_HeroUpgradeClass_Table[7] = {62500,65860,70435,77004,85864,98584,114834,135946,164251,200287,245119,299289,364025,446235,546046,663869,800209,958744,1137880,1343494,1578231};
	end
end
--]]

--英雄升阶吞噬金币计算公式(通用部分)
function coinFormula_HeroUpgradeClass(_exp)
	return 50*_exp;
end

function can_strengthen(_bagId)
	local itemSt = _G.BagManager():getItemByBagId(_bagId)
	forgeLv = itemSt.forgeLv; -- 煅造等级
	strengthenLv = itemSt.strengthenLv; --精炼等级
	if strengthenLv >= _G.MAX_STRENGTHEN_EQUIPMENT then
		return false;
	end	
	
	_G.BagManager():calculateDuanzao(_bagId);
	local size = _G.BagManager():getItemByTypeSize();

	local bagIdArr = {};
	local index = 1;			
	for i=0,size-1 do
		local itemSt =  _G.BagManager():getItemByIndex(i);--获取背包列表中的物品信息	
		local bagItemId = itemSt.bagId;
		local itemBase = itemSt.baseData; --获取物品基础属性
		local name = itemBase.name;
		
		if bagItemId ~= _bagId then 
			bagIdArr[index] = bagItemId;-- 求出了可以精炼的装备
			index = index + 1;
		end
	end

	if #bagIdArr < 1 then 
		return false;
	end
		
	return true;
end
----------------------------------------------女仆相关---------------------------------------------------
SERVANT_MAX_LV = 200; --女仆最大等级

--女仆/人造人属性值计算公式 最终结果=资质+资质*成长率*（等级-1）
function calculateServantAttrValue(_qualification ,_growRate, _lv, _maxAttr)   --资质百分比，成长百分比，等级，资质属性最大值
	if(_qualification < 0 or _growRate < 0 or _lv < 1) then return end
	_qualification = _qualification / 100 * _maxAttr;
	local value = _qualification + _qualification * _growRate * (_lv - 1);
	return ftoi(value)
end

--女仆/人造人升级红点检测
function servant_redPointCheck_levelUp(_index) --_index为-1，遍历所有女仆，否则只用于检测指定索引女仆的红点
	local servantSize = _G.TeamManager():getServantSize();
	if(servantSize < 1) then return false end --没有女仆
	if(_index == -1) then --主界面女仆红点，遍历所有女仆
		local canLevelUp = false;
		for i=0,servantSize-1 do
			canLevelUp = _G.servant_redPointCheck_levelUp_byIndex(i);
			if(canLevelUp) then return true end
		end
		return false;
	else
		return _G.servant_redPointCheck_levelUp_byIndex(_index);
	end
end

function servant_redPointCheck_levelUp_byIndex(_index)
	local servantInfo = _G.TeamManager():getServantByIndex(_index);
	local servantLv = servantInfo.lv;
	local userLv = _G.UserManager():getLevel();
	if(userLv <= servantLv or servantLv == _G.SERVANT_MAX_LV) then --女仆等级不能超过玩家等级
		_G.print("lv");
		return false;
	end

	local servantLevelUpData = _G.ServantLevelUpTable():getItemById(servantLv+1);
	local needMoney = servantLevelUpData.money; --升级所需金币
	local money = _G.UserManager():getMoney(); --现有金币
	if(needMoney > money) then
		_G.print("MONEY");
		return false 
	end;

	local upgradeStuffs = servantLevelUpData.upgradeStuffs;  --升级所需材料 eg:"8041,1|8042,2|8043,3"
	_G.print("upgradeStuffs:" ..upgradeStuffs);
	local upgradeStuffsArry = _G.split(upgradeStuffs, "|");
	local stuffsArry = {};
	for j,v in _G.ipairs(upgradeStuffsArry) do  --遍历所需的所有材料类型
		_G.print("upgradeStuffs:v:" ..v);
		local tab = _G.split(v, ",");
		stuffsArry[j] = {};
		stuffsArry[j].itemId = tab[1]; --材料id
		stuffsArry[j].num = tab[2]; --材料所需数量
	end
	
	local isEnough = 0;
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	local size = _G.BagManager():getItemByTypeSize();
	for k=1, 3 do --#upgradeStuffsArry do --写死3，避免配表中材料类型数大于ui中材料类型控件数
		local itemId = stuffsArry[k].itemId;
		local itemCount = _G.tonumber(stuffsArry[k].num);
		local itemBase = _G.ItemTable():getItemById(itemId);
		local bgItemCount = 0;
		for l=0, size-1 do
			local itemSt = _G.BagManager():getItemByIndex(l);
			if(_G.tonumber(itemId) == itemSt.id) then
				_G.print("item num:" .. itemSt.num);
				bgItemCount = bgItemCount + itemSt.num;
				if(bgItemCount>=itemCount) then  --lua无continue~~~！！！！！
					isEnough = isEnough + 1;
					break 
				end
			end
		end
		if(isEnough ~= k) then 
			_G.print("item");
			return false 
		end --只要有一个材料数量不足，就返回false
	end
	if(isEnough == 3) then --#upgradeStuffsArry) then 
		return true;
	end
end

--改造消耗
--0;100000;8044,1|1;200000;8044,2|2;300000;8044,4|3;400000;8044,6|4;500000;8044,10
--|5;600000;8044,14|6;700000;8044,20|7;800000;8044,30|8;900000;8044,40
reformCostTab = {};
reformCostTab[0] = "0;100000;8044;1"
reformCostTab[1] = "1;200000;8044;2"
reformCostTab[2] = "2;300000;8044;4"
reformCostTab[3] = "3;400000;8044;6"
reformCostTab[4] = "4;500000;8044;10"
reformCostTab[5] = "5;600000;8044;14"
reformCostTab[6] = "6;700000;8044;20"
reformCostTab[7] = "7;800000;8044;30"
reformCostTab[8] = "8;900000;8044;40"

function servant_getReformCost(_lockCount)
	if(_lockCount < 0 or _lockCount > 8) then return end
	return reformCostTab[_lockCount];
end

function servant_redPointCheck_reform(_index, _lockCount) --女仆索引，上锁数量
	_G.print("reform:index:" .. _index .. ";lockCount:" .. _lockCount);
	local servantSize = _G.TeamManager():getServantSize();
	if(servantSize < 1) then return false end --没有女仆
	if(_index == -1) then
		local canReform = false;
		for i=1,servantSize do
			canReform = _G.servant_redPointCheck_reform_byIndex(_index, _lockCount);
			if(canReform) then return true end
		end
	else
		return _G.servant_redPointCheck_reform_byIndex(_index, _lockCount);
	end
end

function servant_redPointCheck_reform_byIndex(_index, _lockCount)
	local servantInfo = _G.TeamManager():getServantByIndex(_index);
	if(servantInfo == nil) then return false end
	local servantLv = servantInfo.lv;
	local userLv = _G.UserManager():getLevel();
	if(userLv	 < _G.SYS_OPENLV_REMODEL) then 
		_G.print("lv");
		return false 
	end

	local costStr = servant_getReformCost(_lockCount);
	local costTab = _G.split(costStr, ";");
	local costMoney = _G.tonumber(costTab[2]);
	local itemId = costTab[3];
	local costItemCount = _G.tonumber(costTab[4]);
	local money = _G.UserManager():getMoney();
	if(money < costMoney) then
		_G.print("money"); 
		return false 
	end

	local bgItemCount = 0;
	_G.BagManager():calculateAllItem(_G.ITEM_TYPE_CONSUME);
	local size = _G.BagManager():getItemByTypeSize();
	_G.print("bagsize:" .. size);
	for i=0, size-1 do
		local itemSt = _G.BagManager():getItemByIndex(i);
		if(_G.tonumber(itemId) == itemSt.id) then
			bgItemCount = bgItemCount + itemSt.num;
			if(bgItemCount >= costItemCount) then
				return true;
			end
		end
	end
	_G.print("item num");
	return false;
end

function  servant_calculateValue(_servantId, _servantLv, _attack, _hp, _grow)
	local servantData  = _G.ServantTable():getItemById(_servantId);
	if(servantData ~= nil) then
		--local id = servantData.id;
		mServantName = servantData.name;
		mServantOpenLv = servantData.openLv
		mServantMaxLv = servantData.maxLv;
		mServantIcon = servantData.icon;
		local maxAttrs = servantData.maxAttrs; --属性最大值 eg:"HP#10000|ATT#1000|GROW#2.0"
		--_G.print("maxAttrs:" ..maxAttrs);
		local maxAttrsTab = _G.split(maxAttrs, "|");
		local mAttrArry = {};
		for i,v in _G.ipairs(maxAttrsTab) do
			--_G.print("maxAttrs:v:" ..v);
			local tab = _G.split(v, "#");
			mAttrArry[i] = {};
			mAttrArry[i].name = tab[1];
			mAttrArry[i].value = tab[2];
		end

		--_G.print("servant grow:" .. _grow);
		local mServantGrow = _grow / 100 * mAttrArry[3].value;	 
		local mServantHp = _G.calculateServantAttrValue(_hp, mServantGrow, _servantLv, mAttrArry[1].value);
		local mServantAttack = _G.calculateServantAttrValue(_attack, mServantGrow, _servantLv, mAttrArry[2].value);

		return mServantAttack, mServantHp, mServantGrow
	end
	return 0, 0, 0
end

--英雄升阶显示等级和颜色
function getHeroShowStrengthenLvAndColor(_strengthenLv)
	local showLv = _strengthenLv
	local color = ""
	local name = ""
	if _strengthenLv >= 0 and _strengthenLv <= 20 then  --阶数
		color = "#548B14"
		name = TextManager():getText("jieshu")
	elseif _strengthenLv <= 30 and _strengthenLv >= 21 then  --极限
		showLv = _strengthenLv - 20
		color = "#21AAD2"
		name = TextManager():getText("jixian")
	elseif _strengthenLv <= 40 and _strengthenLv >= 31 then  --究极
		showLv = _strengthenLv - 30
		color = "#8A2BE2"
		name = TextManager():getText("jiuji")
	elseif _strengthenLv <= 50 and _strengthenLv >= 41 then  --神
		showLv = _strengthenLv - 40
		color = "#CD8500"
		name = TextManager():getText("shen")
	end
	return showLv,color,name
end

function getHeroShowStrengthenLvAndColor2(_strengthenLv)
	local showLv = _strengthenLv
	local color = ""
	local name = ""
	if _strengthenLv >= 0 and _strengthenLv <= 20 then  --阶数
		color = JieColor
		showLv = _strengthenLv
	elseif _strengthenLv <= 30 and _strengthenLv >= 21 then  --极限
		showLv = _strengthenLv - 20
		color = JiXianColor
		name = TextManager():getText("jixian")
	elseif _strengthenLv <= 40 and _strengthenLv >= 31 then  --究极
		showLv = _strengthenLv - 30
		color = JiuJiColor
		name = TextManager():getText("jiuji")
	elseif _strengthenLv <= 50 and _strengthenLv >= 41 then  --神
		showLv = _strengthenLv - 40
		color = ShenColor
		name = TextManager():getText("shen")
	end
	return showLv,color,name
end

--英雄升阶字体颜色
JieColor = _G.SuperTools():createColor4B("548B14");
JiXianColor = _G.SuperTools():createColor4B("21AAD2");
JiuJiColor = _G.SuperTools():createColor4B("8A2BE2");
ShenColor = _G.SuperTools():createColor4B("CD8500");

ZHUANSTR = _G.TextManager():getText("z")
JIESTR = _G.TextManager():getText("jie")
JIXIANSTR = _G.TextManager():getText("jixian")
JIUJISTR = _G.TextManager():getText("jiuji")
SHENSTR = _G.TextManager():getText("shen")
--============================全局变量================================

--打开背包方式的枚举表
OPEN_BAG_TYPE = _G.createEnumTable({"NORMAL_OPEN","HERO_SELECT_EQUIP","XINGQIUSHUOWEI_OPEN", "RUNE_OPEN", "RONGLU_HERO","RONGLU_EQUIP","RONGLU_RUNE","STRENGTHEN_OPEN","FENJIE_HERO","RONGLU_CARD","REDUCE_HERO","REBIRTH_HERO"}) 

BAG_STATE = _G.createEnumTable({"EQUIP","PROPS","HERO","RUNE","CRYSTAL"});

CRYSTAL_STATE = _G.createEnumTable({"CHUNJING","JULING","GUANZHU","TUJIAN"});

recruitCmdMap = {};
recruitCmdMap[1] = "drawCard:zhaomuquan1:0"
recruitCmdMap[2] = "drawCard:zhaomuquan10:0"
recruitCmdMap[3] = "drawCard:rmb1:0:-1"
recruitCmdMap[4] = "drawCard:rmb10:0:-1"

recruitCmdMap[5] = "drawCard:zhaomuquan1:1"	
recruitCmdMap[6] = "drawCard:zhaomuquan10:1"
recruitCmdMap[7] = "drawCard:rmb1:1"
recruitCmdMap[8] = "drawCard:rmb10:1"

MAX_STAR_LV = 7;				--最高星级
MAX_STRENGTHEN_EQUIPMENT = 30;	--装备最高强化等级 (ban VN de 10; ban Brazil = 30 -> theo Brazil: +30 moi 'hoan my')
MAX_HERO_STRENGTHENLV = 41;		--英雄最大阶级
MAX_HERO_STRENGTHENLV_CRITICALPOINT = 20;	--英雄升阶突破临界点

--升阶开放等级
OPENLV_HERO_UPGRADE_STRENGTHENLV = 1;

--小伙伴开放等级限制
PARTENER_MAP = {};

PARTENER_MAP[0] = 16;
PARTENER_MAP[1] = 30;
PARTENER_MAP[2] = 40;
PARTENER_MAP[3] = 45;
PARTENER_MAP[4] = 50;
PARTENER_MAP[5] = 60;
PARTENER_MAP[6] = 65;
PARTENER_MAP[7] = 70;

-- 队伍位置解锁等级限制
TeamSeatUnlockLvMap = {}
TeamSeatUnlockLvMap[0] = 0
TeamSeatUnlockLvMap[1] = 0
TeamSeatUnlockLvMap[2] = 10
TeamSeatUnlockLvMap[3] = 20 -- 20
TeamSeatUnlockLvMap[4] = 45 -- 45

TEAM_HERO_NULL = -1;

-- 物品边框
itemKuangMap = {};
itemKuangMap[1] = 5256;	--白
itemKuangMap[2] = 5257;	--绿
itemKuangMap[3] = 5258;	--蓝
itemKuangMap[4] = 5259;	--紫
itemKuangMap[5] = 5260;	--橙
itemKuangMap[6] = 5261;	--红
itemKuangMap[7] = 5262;	--金
itemKuangMap[8] = 5262;	--一转
itemKuangMap[9] = 5262;	--二转

--物品底框
itemBackgroundMap = {};
itemBackgroundMap[1] = 5249;	--白
itemBackgroundMap[2] = 5250;	--绿
itemBackgroundMap[3] = 5251;	--蓝
itemBackgroundMap[4] = 5252;	--紫
itemBackgroundMap[5] = 5253;	--橙
itemBackgroundMap[6] = 5254;	--红
itemBackgroundMap[7] = 5255;	--金
itemBackgroundMap[8] = 5255;	--一转
itemBackgroundMap[9] = 5255;	--二转

--角色圆形底框
heroBackgroundMap = {};
heroBackgroundMap[1] = 5016;	--一阶
heroBackgroundMap[2] = 5017;	--二阶
heroBackgroundMap[3] = 5018;	--三阶
heroBackgroundMap[4] = 5019;	--四阶
heroBackgroundMap[5] = 5029;	--五阶
heroBackgroundMap[6] = 5108;	--六阶
heroBackgroundMap[7] = 5129;	--七阶

--结算界面有较大差别就单独做一个类型
BATTLE_TYPE_GUANQIA = 1;
BATTLE_TYPE_WUDAOHUI =2;
BATTLE_TYPE_CUOWEISHIKONG = 3;

-- 对应图标id
wupinTypeIcon = {}
wupinTypeIcon[0] = 5044 -- 金币
wupinTypeIcon[1] = 5030 -- 钻石
wupinTypeIcon[2] = 5024 -- 经验
wupinTypeIcon[3] = 5031 -- 体力
wupinTypeIcon[7] = 5264 -- 斗士币
wupinTypeIcon[8] = 5203 -- 刀锋币
wupinTypeIcon[9] = 5063 --斗士币
wupinTypeIcon[10] = 5063 -- 公会
wupinTypeIcon[12] = 5063 --好友技能点

--主界面特效 提前加载，免得show主界面的时候卡
mainUiEffect = {};
mainUiEffect[1] = 40024;
mainUiEffect[2] = 40062;
mainUiEffect[3] = 40020;
mainUiEffect[4] = 40063;
mainUiEffect[5] = 40023;
mainUiEffect[6] = 40025;

--聊天表情ID
faceID = {}
faceID[0] = 5379;
faceID[1] = 5379;
faceID[2] = 5379;
faceID[3] = 5379;
faceID[4] = 5379;
faceID[5] = 5379;
faceID[6] = 5379;
faceID[7] = 5379;
faceID[8] = 5379;
faceID[9] = 5379;
faceID[10] = 5379;
faceID[11] = 5379;
faceID[12] = 5379;
faceID[13] = 5379;
faceID[14] = 5379;
faceID[15] = 5379;

--聊天表情编码
faceCode = {}
faceCode[0] = "[5379]";
faceCode[1] = "[5379]";
faceCode[2] = "[5379]";
faceCode[3] = "[5379]";
faceCode[4] = "[5379]";
faceCode[5] = "[5379]";
faceCode[6] = "[5379]";
faceCode[7] = "[5379]";
faceCode[8] = "[5379]";
faceCode[9] = "[5379]";
faceCode[10] = "[5379]";
faceCode[11] = "[5379]";
faceCode[12] = "[5379]";
faceCode[13] = "[5379]";
faceCode[14] = "[5379]";
faceCode[15] = "[5379]";

faceGifID = {}
faceGifID[0] = 99900
faceGifID[1] = 99901
faceGifID[2] = 99902
faceGifID[3] = 99903
faceGifID[4] = 99904
faceGifID[5] = 99905
faceGifID[6] = 99906
faceGifID[7] = 99907
faceGifID[8] = 99908
faceGifID[9] = 99909
faceGifID[10] = 99900
faceGifID[11] = 99901
faceGifID[12] = 99902
faceGifID[13] = 99903
faceGifID[14] = 99904
faceGifID[15] = 99905

faceGifCode = {};
faceGifCode[0] = "{99900}"
faceGifCode[1] = "{99901}"
faceGifCode[2] = "{99902}"
faceGifCode[3] = "{99903}"
faceGifCode[4] = "{99904}"
faceGifCode[5] = "{99905}"
faceGifCode[6] = "{99906}"
faceGifCode[7] = "{99907}"
faceGifCode[8] = "{99908}"
faceGifCode[9] = "{99909}"
faceGifCode[10] = "{99900}"
faceGifCode[11] = "{99901}"
faceGifCode[12] = "{99902}"
faceGifCode[13] = "{99903}"
faceGifCode[14] = "{99904}"
faceGifCode[15] = "{99905}"


itemTypeToId = {};
itemTypeToId[0] = 8717 -- 金币
itemTypeToId[1] = 8719 -- 钻石
itemTypeToId[2] = 8718 -- 体力
itemTypeToId[3] = 8790 -- 徽章
itemTypeToId[8] = 8721 -- 刀锋币
itemTypeToId[9] = 8722 -- 斗士币

skillKuang = {}
skillKuang[1] = 5562;
skillKuang[2] = 5563;
skillKuang[3] = 5564;
skillKuang[4] = 5565;
skillKuang[5] = 5566;

worldMatchDuanIcon = {}  --段位图标
worldMatchDuanIcon[1] = "20274"
worldMatchDuanIcon[2] = "20273"
worldMatchDuanIcon[3] = "20272"
worldMatchDuanIcon[4] = "20271"
worldMatchDuanIcon[5] = "20270"
worldMatchDuanIcon[6] = "20269"
worldMatchDuanIcon[7] = "20268"
worldMatchDuanIcon[8] = "20267"
worldMatchDuanIcon[9] = "20266"

--星级颜色
STAR_COLOR = {}
STAR_COLOR[1] = _G.SuperTools():createColor4B("bdbdbd");
STAR_COLOR[2] = _G.SuperTools():createColor4B("73c623");
STAR_COLOR[3] = _G.SuperTools():createColor4B("3098dc");
STAR_COLOR[4] = _G.SuperTools():createColor4B("9264d9");
STAR_COLOR[5] = _G.SuperTools():createColor4B("eb7214");
STAR_COLOR[6] = _G.SuperTools():createColor4B("e32644");
STAR_COLOR[7] = _G.SuperTools():createColor4B("ecc100");

--摇骰
bigShai = {"20465", "20466", "20467", "20468", "20469", "20470"}  
smallShai = {"20457", "20458", "20459", "20460", "20461", "20462"}

---- 系统开放等级 begin ------
SYS_OPENLV_ARENA = 17 -- 竞技场
SYS_OPENLV_BLADEMAZE = 35 -- 刀锋迷宫
SYS_OPENLV_MINE = 41 -- 星球守护（矿域寻宝）
SYS_OPENLV_FLYDISK = 25 -- 飞盘
SYS_OPENLV_SPACE = 21 --副本（其中最低等级要求为21级的错位时空）
SYS_OPENLV_QIYU = 38 -- 奇遇
SYS_OPENLV_TEAM_OPEN = 10; -- 队伍的第三个位置开启
SYS_OPENLV_TEAM_FOUR_OPEN = 20; -- 队伍的第四个位置开启
SYS_OPENLV_LIMITED_PARTNER = 10 -- 限时伙伴
SYS_OPENLV_ALLIANCE = 25 -- 联盟
SYS_OPENLV_RONGLU = 0 -- 熔炉
SYS_OPENLV_RANK = 0 -- 排行榜
SYS_OPENLV_NIUDAN = 0 -- 扭蛋
SYS_OPENLV_MAIL = 0 -- 邮件
SYS_OPENLV_BATTLE = 30 -- 精英战役
SYS_OPENLV_NORMAL_SHOP = 0 -- 商店
SYS_OPENLV_NORMAL_3v3 = 50 -- 3v3
SYS_OPENLV_VIP_SHOP = 0 -- vip商店
SYS_OPENLV_RISK = 12 --冒险
SYS_OPENLV_WORLD = 28 --世界BOSS
SYS_OPENLV_PARTNER_BAR = 5 -- 小伙伴 这里的设定只是用于右下角的开放显示
SYS_OPENLV_PARTNER = 16 -- 小伙伴
SYS_OPENLV_KING = 42 -- 跨服竞技场
SYS_OPENLV_REBIRTH = 53 --转生
SYS_OPENLV_MANOR = 200 -- 虚空领地
SYS_OPENLV_RUNE = 40; -- 符文
SYS_OPENLV_FRIEND = 31; -- 好友
SYS_OPENLV_CHAT = 20; --聊天
SYS_OPENLV_XSHD = 6; --限时活动
SYS_OPENLV_KALINTA = 40; --卡林塔
SYS_OPENLV_HONGCHOUJUNYAOSAI = 27; --红绸军要塞
SYS_OPENLV_YUZHOUWUDAOHUI = 60; --宇宙武道会
SYS_OPENLV_HEROTRAIN = 35; --英雄修炼
SYS_OPENLV_HEROREDUCE = 36; --英雄分解
SYS_OPENLV_HANDBOOK = 1;--图鉴
SYS_OPENLV_SERVANT = 7; --女仆
SYS_OPENLV_HEROHALL = 32;--英雄殿堂
SYS_OPENLV_REMODEL = 44; --女仆改造
SYS_OPENLV_BIANGQIANG = SYS_OPENLV_SERVANT  --变强
SYS_OPENLV_HATCH = 37                                 -- 孵化系统
SYS_OPENLV_QA = 22									--知识问答
SYS_OPENLV_CARNIE = 29								--游乐场

SYS_OPENLV_BATTLE_AUTO = 20;
SYS_OPENLV_BATTLE_SPEED_LEVEL_2 = 15;
SYS_OPENLV_BATTLE_SPEED_VIP_2 = 2;
SYS_OPENLV_BATTLE_SPEED_VIP_3 = 3;
SYS_OPENLV_BATTLE_SPEED_LEVEL_3 = 35;	--x1.8 mo o cap 35 (thiet ke goc battle_setting)

SYS_OPENLV_SHANGDIAN_SHIKONG = 18;  --时空商店
SYS_OPENLV_WORLDMATCH = 65 --锦标赛
SYS_OPENLV_JSSGW = 21 --精神时光屋

VIP_MAX_LV = 16;


SYS_OPENLV_HERO_CHARACTER = 25; --性格系统开放等级 升阶达到25

SYS_OPENLV_CRYSTAL = 50 --纯晶开放等级
MAX_CRYSTAL_LV = 21; --纯晶聚灵最大等级

SYS_OPENLV_HERO = 1 --精灵界面开放等级
WM_CHEER_OPENLV = 70 --助威后3个位置解锁等级
WM_EMBATTLE_FOURTH_OPENLV = 70 --布阵第4个位置解锁等级
SYS_OPENLV_WANFA = SKXLD_OPEN_LV_MIX  --玩法
---- 系统开放等级 end ------

---- spine卡牌显示界面id -----
SPINE_SHOW_ZHUZHAN = "8" --助战英雄

---- spine卡牌显示界面id end -----

SYS_OPENLV_HERO_CHARACTER = 25; --性格系统开放等级 升阶达到25

SYS_OPENLV_CRYSTAL = 50 --纯晶开放等级
MAX_CRYSTAL_LV = 21; --纯晶聚灵最大等级

SYS_OPENLV_HERO = 1 --精灵界面开放等级

WM_CHEER_OPENLV = 70 --助威后3个位置解锁等级
WM_EMBATTLE_FOURTH_OPENLV = 70 --布阵第4个位置解锁等级
---- 系统开放等级 end ------

---- spine卡牌显示界面id -----
SPINE_SHOW_YINGXING_XIANGQING = "1" --队伍界面
SPINE_SHOW_YINGXING_SHENGJIE = "2" --英雄升阶界面
SPINE_SHOW_XIAOHUOBAN = "3" --小伙伴界面
SPINE_SHOW_YINGXING_ZHUANSHENG = "4" --转生界面
SPINE_SHOW_XIANSHIHUOBAN = "5" --限时伙伴界面
SPINE_SHOW_TIANKONGZHIZHU = "6" --天空之柱界面
SPINE_SHOW_BEIBAO = "7" --背包
SPINE_SHOW_ZHUZHAN = "8" --助战英雄
SPINE_SHOW_YINGXING_DETAIL = "9" --英雄详情2
SPINE_SHOW_CHUNJING = "10" --纯晶界面
SPINE_SHOW_ZUIQINAGWANGZHE = "11" --宇宙最强精灵
SPINE_SHOW_WORLDMATCH_OPPONENT = "12" --锦标赛对手英雄
SPINE_SHOW_WORLDMATCH_EMBATTLE = "13" --锦标赛上阵界面
SPINE_SHOW_WORLDMATCH_STAR = "14" --锦标赛荣耀名人堂
SPINE_SHOW_HatchMain = "15" --孵化主界面
SPINE_SHOW_RaceMain  = "16" --赛马主界面
SPINE_SHOW_RaceJiesuan = "17" --赛马结算界面
---- spine卡牌显示界面id end -----

IS_FROME_GUIDE = false; --是否第一章最后一关 第二章最后一关
IS_FROME_GUIDE2 = false; --是否10进入上阵界面
IS_FROME_GUIDE3 = false; --是否10进入队伍界面
CURINDEXTIME = 1;
FIGHTIMG_ID = 99584; --战力图片id

YUNYINGHUODONG_GUAGUALEPOS = 0;  --运营活动里刮刮乐item的位置
YUNYINGHUODONG_GUAGUALEFIRST = true;  --是否是重新选择主题后进入刮刮乐界面
IS_QA_ING = false;		--是否正在知识问答界面中
CARNIE_RED = {0, 0, 0}  --游乐场红点显示:扑克，骰子，赛跑

-- IphoneX处理
function IphoneXHandleRight(rightLayoutTab, move)
	
	if _G.ConfigManager():geIphoneX() == false then
		return
	end
	local M_move = -44
	if move ~= nil then
		M_move = move
	end
	for k,v in _G.pairs(rightLayoutTab) do
		v:setPositionXY(v:getPosition().x + M_move,v:getPosition().y);
	end
end
function IphoneXHandleLeft(LeftLayoutTab, move)
	
	if _G.ConfigManager():geIphoneX() == false then
		return
	end

		local M_move = 44
	if move ~= nil then
		M_move = move
	end
	for k,v in _G.pairs(LeftLayoutTab) do
		v:setPositionXY(v:getPosition().x + M_move,v:getPosition().y);
	end
end
function IphoneXHandleScaleX(scaleLayoutTab, scaleX)
	
	if _G.ConfigManager():geIphoneX() == false then
		return
	end

	local M_scale = 0.8
	if scaleX ~= nil then
		M_scale = scaleX
	end
	for k,v in _G.pairs(scaleLayoutTab) do
		v:setScaleX(M_scale);
	end
end

function stringToCharArr(str)
    local len  = #str
    local left = 0
    local arr  = {0, 0xc0, 0xe0, 0xf0, 0xf8, 0xfc}
    local t = {}
    local start = 1
    local wordLen = 0
    while len ~= left do
        local tmp = _G.string.byte(str, start)
        local i   = #arr
        while arr[i] do
            if tmp >= arr[i] then
                break
            end
            i = i - 1
        end
        wordLen = i + wordLen
        local tmpString = _G.string.sub(str, start, wordLen)
        start = start + i
        left = left + i
        t[#t + 1] = tmpString
    end
    return t
end

--获取字符长度，汉字和英文等都是1个长度
function getStringLen(str)
    local tbStr = stringToCharArr(str)
    return #tbStr
end

--纯晶可以聚灵的等级
function getCanJuLingLevel()
	local teamLv = _G.UserManager():getLevel();
	local jl_maxLv = 1
	
	for i = 1, _G.MAX_CRYSTAL_LV do
		local crystalLvData = _G.CrystalLvTable():getCrystalLvDataByIdAndLv(20001,i)
		local teamLvLimit = crystalLvData.teamLvLimit
		if teamLvLimit <= teamLv then
			jl_maxLv = i
		else
			break
		end
	end
	return jl_maxLv
end

--世界锦标赛对手信息
Worldmatch_emeny_info = {}
Worldmatch_emeny_info.name = ""  --名称
Worldmatch_emeny_info.headIcon = "" --头像id
Worldmatch_emeny_info.iconKuang = "" --头像框
Worldmatch_emeny_info.lv = "" --头像框

--世界锦标赛当前显模式显示的文本 强/原/禁
function getCurWorldmatchModTxtAndColor(_heroId)
	local curMod = WorldTeamManager():getCurMod()
	local curModMsgStr = WorldTeamManager():getCurModMsgStr()
	
	--Print("curModMsgStr : "..curModMsgStr)
	--Print("curMod : "..curMod)
	--Print("_heroId : ".._heroId)
	local redColor = _G.SuperTools():createColor4B("ED2811")
	local blueColor = _G.SuperTools():createColor4B("921AE4")
	
	if SuperTools():hasTag(curModMsgStr, _heroId) == false then
		return "",redColor,""
	end
	
	if curMod == 1 then
		--禁用模式
		return TextManager():getText("worldmatch_jin"),blueColor,"20179"
	elseif curMod == 2 then
		--增强模式
		return TextManager():getText("worldmatch_qiang"),redColor,"20181"
	elseif curMod == 3 then
		--削弱模式
		return TextManager():getText("worldmatch_yuan"),redColor,"20265"
	end
	
	return "",redColor,""
end

function getCurWorldmatchModTxtAndColorByMod(_mod)

	local redColor = _G.SuperTools():createColor4B("ED2811")
	local blueColor = _G.SuperTools():createColor4B("921AE4")

	if _mod == 1 then
		--禁用模式
		return TextManager():getText("worldmatch_jin"),blueColor,"20179"
	elseif _mod == 2 then
		--增强模式
		return TextManager():getText("worldmatch_qiang"),redColor,"20181"
	elseif _mod == 3 then
		--削弱模式
		return TextManager():getText("worldmatch_yuan"),redColor,"20265"
	end
	
	return "",redColor,""
end

function timeFormat(time)
    local hour = _G.math.floor(time/3600);
    local minute = _G.math.mod(_G.math.floor(time/60), 60)
    local second = _G.math.mod(time, 60) 

    if hour < 10 then
		hour = "0"..hour
	end
	if minute < 10 then
		minute = "0"..minute
	end
	if second < 10 then
		second = "0"..second
	end
		
    return hour, minute, second
end

function isDressAndTips(heroBagId, mType)
	local curHeroProp = _G.HeroManager():getHeroFromCallMap(heroBagId):getProperty();
	local crystalEquipSize = curHeroProp:getEquipCrystalSize()
	
	local tipsKey = ""
	if mType == 0 then
		tipsKey = "hero_tuihua_dress_tip"  --退化
	elseif mType == 1 then
		tipsKey = "hero_fenjie_dress_tip"	--分解
	elseif mType == 2 then
		tipsKey = "hero_rebirth_dress_tip"	--重生
	elseif mType == 3 then
		tipsKey = "hero_tupo_tip"	--突破
	end
	
	if crystalEquipSize > 0 then
		local dressName = _G.TextManager():getText("hero_dress_crystal")
		local tips = _G.TextManager():getText2(tipsKey,dressName)
		return true , tips
	end
	
	local size = curHeroProp:getHeroEquipVecSize();
	for i = 0,size - 1 do
		local equipId = curHeroProp:getHeroEquipByPart(i).mEquipId;
		if equipId ~= "" then
			local dressName = _G.TextManager():getText("hero_dress_equip")
			local tips = _G.TextManager():getText2(tipsKey,dressName)
			return true , tips
		end
	end
	
	local runeStr = curHeroProp:getRuneStr()
	--_G.print("runeStr[1] : "..runeStr)
	local runeData = _G.split(runeStr,";");
	for i,v in _G.pairs(runeData) do
		local tab = _G.split(v,"_");
		if tab[1] ~= "0" and tab[1] ~= "" then
			local dressName = _G.TextManager():getText("hero_dress_rune")
			local tips = _G.TextManager():getText2(tipsKey,dressName)
			return true , tips
		end
	end
	
	return false,""
end