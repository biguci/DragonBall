local richText1 = nil; 	--产出
local richText2 = nil;	--占领奖励
local richText3 = nil;	--唯一buff
local richText4 = nil;	--1h战斗与易手次数
local richText_Num = nil;--今日易手与buff加成
local heroJson = {};
local logsStr = {};
local heroStr = {};
local occupierId = "-1"
local pointId = -1;

local rootNode
local tcksbk_text1
local tcksbk_text2
local tcksbk_text3
local tcksbk_text4
local tcksbk_text4Panel
local tcksbk_textNum
local tcksbk_typeName
local tcksbk_typeIcon
local tcksbk_noText
local tcksbk_minePanel
local tcksbk_threePanel
local zqzs_phb_fightPower
local tcksbk_mineTime
local zqzs_phb_fightPower_1
local tcksbk_profit
local tcksbk_headKuang
local tcksbk_head
local tcksbk_name
local tcksbk_serverName
local tcksbk_zdl
--local tcksbk_lv



function init()
	rootNode = this:getLayout();

	tcksbk_text1 = _G.CTypeCast:findText(rootNode, "tcksbk_text1");
	tcksbk_text2 = _G.CTypeCast:findText(rootNode, "tcksbk_text2");
	tcksbk_text3 = _G.CTypeCast:findText(rootNode, "tcksbk_text3");
	tcksbk_text4 = _G.CTypeCast:findText(rootNode, "tcksbk_text4");
	tcksbk_text4Panel = _G.CTypeCast:findLayout(rootNode, "tcksbk_text4Panel");
	tcksbk_textNum = _G.CTypeCast:findText(rootNode, "tcksbk_textNum");
	tcksbk_typeName = _G.CTypeCast:findText(rootNode, "tcksbk_typeName");
	tcksbk_typeIcon = _G.CTypeCast:findImageView(rootNode, "tcksbk_typeIcon");
	tcksbk_noText = _G.CTypeCast:findLayout(rootNode, "tcksbk_noText");
	tcksbk_minePanel = _G.CTypeCast:findLayout(rootNode, "tcksbk_minePanel");
	tcksbk_threePanel = _G.CTypeCast:findLayout(rootNode, "tcksbk_threePanel");
	tcksbk_mineTime = _G.CTypeCast:findText(rootNode, "tcksbk_mineTime");
	tcksbk_profit = _G.CTypeCast:findText(rootNode, "tcksbk_profit");
	tcksbk_headKuang = _G.CTypeCast:findImageView(rootNode, "tcksbk_headKuang");
	tcksbk_head = _G.CTypeCast:findImageView(rootNode, "tcksbk_head");
	tcksbk_name = _G.CTypeCast:findText(rootNode, "tcksbk_name");
	tcksbk_serverName = _G.CTypeCast:findText(rootNode, "tcksbk_serverName");
	tcksbk_zdl = _G.CTypeCast:findText(rootNode, "tcksbk_zdl");
	tcksbk_typeIcon_2 = _G.CTypeCast:findImageView(rootNode, "tcksbk_typeIcon_2");
	--tcksbk_lv = _G.CTypeCast:findText(rootNode, "tcksbk_lv");

	richText1 = _G.RichText:create(tcksbk_text1);
	richText2 = _G.RichText:create(tcksbk_text2);
	richText3 = _G.RichText:create(tcksbk_text3);
	richText4 = _G.RichText:create(tcksbk_text4);
	richText_Num = _G.RichText:create(tcksbk_textNum);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end

	_G.print("===tanchukuang_hongchoujun_judian===");
	_G.print("_jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);

	pointId = content["pointId"];
	local changeCount = content["changeCount"];
	local attCount = content["attCount"];
	local hasOccupier = content["hasOccupier"];
	local occupier = content["occupier"];
	local ralateCount = content["ralateCount"];
	local logs = content["logs"];	
	
	heroJson = "";  --查看队伍用，队伍英雄
	logsStr = "";   --查看详情用，相当于战绩啦
	heroStr = "";	--查看队伍用，玩家头像
	occupierId = "-1";

	for k, v in _G.pairs(logs) do
		local win = v["win"];
		local attacker = v["attacker"];
		local defender = v["defender"];
		if(k == #logs) then
			logsStr = logsStr .. win .. "#" .. attacker .. "#" .. defender;
		else
			logsStr = logsStr .. win .. "#" .. attacker .. "#" .. defender .. ";";
		end
	end

	richText_Num:setString("Số lần đổi chủ hôm nay #ffcc00"..changeCount.." lần".." #fdf8bfBUFF tăng #ffcc00"..(changeCount*10).."%");
	richText4:setString("Điểm này gần đây bị thách đấu #00ff00"..attCount.."#ffffff lần, đổi chủ #00ff00"..changeCount.."#ffffff lần");
	
	local hollowData = _G.HollowTable():getItemById(pointId);
	if(hollowData == nil) then return end
	local text1 = hollowData.text1;
	local text2 = hollowData.text2;
	local text3 = hollowData.text3;
	local hollowType = hollowData.type;
	local hollowIcon = hollowData.icon;
	local hollowName = hollowData.name;
	
	
	local str = ",#fdf8bf Liên kết #ffcc00"..ralateCount.."#fdf8bf điểm, sản lượng server tăng #ffcc00"..(ralateCount*10).."%";
	if(pointId == 21) then
		tcksbk_typeIcon:setVisible(false)
		tcksbk_typeIcon_2:setVisible(true)
		tcksbk_typeIcon_2:loadTexture(hollowIcon);
		str = "";
	else
		tcksbk_typeIcon:setVisible(true)
		tcksbk_typeIcon_2:setVisible(false)
		tcksbk_typeIcon:loadTexture(hollowIcon);	
	end

	richText1:setString(text1 .. str);
	richText2:setString(text2);
	richText3:setString(text3);


	tcksbk_typeName:setString(hollowName);
	
	if(hasOccupier > 0) then 
		local tongName = occupier["tongName"];
		local serverName = occupier["serverName"];
		local name = occupier["name"];
		local lv = occupier["lv"];
		local head = occupier["head"];
		local headFrame = occupier["headFrame"];
		local gs = occupier["gs"];
		local keepMinute = occupier["keepMinute"];
		local profit = occupier["profit"];
		occupierId = _G.tostring(occupier["occupierId"]);
		local uuid = _G.UserManager():getUuid();
		uuid = _G.tostring(uuid);

		if(uuid == occupierId) then  --自己占领
			tcksbk_minePanel:setVisible(true);
			tcksbk_threePanel:setVisible(false);
			tcksbk_noText:setVisible(false);



			local day = _G.math.floor(keepMinute / (60 * 24));
			local hour = _G.math.floor((keepMinute % (60 * 24)) / 60);
			local minute = _G.math.floor(((keepMinute % (60 * 24)) % 60));
			
			local str = "";
			if day>0 then
				str = str .. ((day>=10 and day) or ("0" .. day));
				str = str .. " " .. TextManager():getText("day") .. " ";
			end
			if hour>0 then
				str = str .. ((hour>=10 and hour) or ("0" .. hour));
				str = str .. " " .. TextManager():getText("hour") .. " ";
			end
			if minute>0 then
				str = str .. ((minute>=10 and minute) or ("0" .. minute));
				str = str .. " " .. TextManager():getText("minute") .. " ";
			end
			tcksbk_mineTime:setString(str);
			tcksbk_profit:setString(profit .. " điểm");

		else
			tcksbk_minePanel:setVisible(false);
			tcksbk_threePanel:setVisible(true);
			tcksbk_noText:setVisible(false);

			tcksbk_name:setString(name);
			tcksbk_serverName:setString(serverName);
			gs = _G.num_length_ctrl(gs);
			tcksbk_zdl:setString(gs);
			--tcksbk_lv:setString(lv);
			
			tcksbk_head:loadTexture(head);
			tcksbk_headKuang:loadTexture(headFrame);
			--bg
		end

		local heros = occupier["heros"];
		local herosData = {}
		herosData["heros"] = {}
		
		for k,v in _G.pairs(heros) do  --
			_G.table.insert(herosData["heros"], v)
		end
		
		if #heros > 0 then
			--local str = "{\"name\":"..name..",\"head\":"..head..",\"headFrame\":"..headFrame..",\"lv\":"..lv.."\"}";

			if tongName == nil then tongName = "" end
			heroJson = _G.cjson.encode(herosData);	
			heroStr = occupierId.."_"..pointId.."_"..name.."_"..head.."_"..headFrame.."_"..lv .. "_" .. tongName .. "_" .. serverName;
		end

	else
		tcksbk_minePanel:setVisible(false);
		tcksbk_threePanel:setVisible(false);
		tcksbk_noText:setVisible(true);
	end
	this:show();


	_G.UIManager():FireEvent(_G.UE_HIDE, "")
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========onClick name:"..name);
	if(name == "tcksbk_txPanel") then  --点击头像查看队伍
		if(heroJson ~= "" and heroStr ~= "") then
			_G.print("heroJson:" .. heroJson);
			_G.UIManager():FireEvent2s(_G.UE_SHOW, heroStr, heroJson, "tanchu_yingxiongbang");
		else
			
		end
	elseif(name == "tcksbk_xiangqing") then
			_G.print("logsStr:" .. logsStr);
			if(logsStr == "") then
				_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("nowar_tips"), "", "", "tanchukuang");
				return;
			end
			_G.UIManager():FireEvent1s(_G.UE_SHOW, logsStr, "tanchu_hongchoujun_zhanji");
	elseif(name == "tcksbk_fight" or name == "tcksbk_fightNoEnemy") then
		local msg = "hollow:occupy:".. occupierId .. ":" .. pointId;
		_G.sendC2SCmd(msg);
		_G.UIManager():addFightHideUI("fuben_hongchoujunyaosai");
		_G.UIManager():addFightHideUI("tanchu_hongchoujun_judian");
	elseif(name == "tcksbk_close") then
		_G.UIManager():FireEvent(_G.UE_SHOW, "fuben_hongchoujunyaosai");
		this:close();
	end
end