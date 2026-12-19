
local guizeRichText
local guizeshuomingTitleId = 8224;
local jianglishuomingTitleId = 8351;

local rootNode
local zqzs_guize
local zqzs_guizeScroll

function init()
	rootNode = this:getLayout();
	zqzs_guize = _G.CTypeCast:findText(rootNode, "zqzs_guize");
	zqzs_guizeScroll = _G.CTypeCast:findScrollView(rootNode, "zqzs_guizeScroll");
	guizeshuoming_title = _G.CTypeCast:findImageView(rootNode, "guizeshuoming_title");
	guizeRichText = _G.RichText:create(zqzs_guize);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		this:show();
		local titleId = guizeshuomingTitleId;
		local content = "";
		if(_arg0 == "wudaohui") then --0:武道会规则说明
			content = _G.TextManager():getText("wudaohui_rule");
		elseif(_arg0 == "zuiqiangwangzhe") then --1:最强王者
			content = _G.TextManager():getText("zuiqiangwangzhe_rule");
		elseif(_arg0 == "xianshihuoban") then  --限时伙伴
			content = _G.TextManager():getText("xianshihuoban_rule")
		elseif(_arg0 == "zuiqiangzhanshi") then 
			content = _G.TextManager():getText("zuiqiangzhanshi_rule")
		elseif(_arg0 == "xingshoushouwei") then --星球守卫
			content = _G.TextManager():getText("xingshoushouwei_rule")	
		elseif(_arg0 == "xingyunfanpai") then  --幸运翻牌
			content = _G.TextManager():getText("xingyunfanpai_rule");	
		elseif(_arg0 == "jubaopeng") then     --聚宝盆
			content = _G.TextManager():getText("jubaopeng_rule");	
		elseif(_arg0 == "qiyu") then     --巴比迪
			content = _G.TextManager():getText("qiyu_rule");	
		elseif(_arg0 == "hero_zhuansheng") then     --英雄转生
			content = _G.TextManager():getText("hero_zhuansheng_rule");	
		elseif(_arg0 == "hero_shengjie") then     --英雄升阶
			content = _G.TextManager():getText("hero_shengjie_rule");	
		elseif(_arg0 == "jingshenshiguangwu") then
			content = _G.TextManager():getText("jingshenshiguangwu_rule");
		elseif(_arg0 == "shijieboss") then
			content = _G.TextManager():getText("shijieboss_rule");
		elseif(_arg0 =="ronglu_hecheng") then
			content = _G.TextManager():getText("ronglu_hecheng_rule");
		elseif(_arg0 =="ronglu_fenjie") then
			content = _G.TextManager():getText("ronglu_fenjie_rule");	
		elseif(_arg0 == "lianmeng_fuben") then
			content = _G.TextManager():getText("lianmeng_fuben_rule");	
		elseif(_arg0 == "wudaohui_reward") then
			content = _G.TextManager():getText("wudaohui_reward_rule");
			titleId = jianglishuomingTitleId;
		elseif(_arg0 == "xiulian_room") then
			content = _G.TextManager():getText("xiulian_room_rule");
		elseif(_arg0 == "hongchoujunyaosai") then
			content = _G.TextManager():getText("hongchoujunyaosai_rule");
		elseif(_arg0 == "peiyangshi") then
			content = _G.TextManager():getText("peiyangshi")
		elseif(_arg0 == "yingxiongdiantang") then
			content = _G.TextManager():getText("yingxiongdiantang_rule")
		elseif(_arg0 == "yuzhouwudaohui") then  --宇宙武道会
			content = _G.TextManager():getText("yzwdh_wanfashuoming")
		elseif(_arg0 == "fanbeizhuanpan") then  --翻倍转盘活动
			content = _G.TextManager():getText("fanbeizhuanpan_rule")		
		elseif(_arg0 == "baiwanzhaocai") then  --百万招财
			content = _G.TextManager():getText("baiwanzhaocai_rule")
		elseif(_arg0 == "skxld") then --时空巡逻队
		    content = _G.TextManager():getText("st_secret_rule");
		elseif(_arg0 == "replacehero") then --好友助战
		    content = _G.TextManager():getText("haoyouxitongfubenzhuzhan");
		elseif(_arg0 == "friendsys_sendpiece") then --好友碎片赠送
		    content = _G.TextManager():getText("suipianzengsongshuoming");
		elseif(_arg0 == "worldmatch") then --世界锦标赛
			content = _G.TextManager():getText("worldmatch_guize");
		elseif(_arg0 == "crystal_guize_shuo") then --纯晶
			content = _G.TextManager():getText("crystal_guize_shuo");
		elseif(_arg0 == "qa") then --问答
			content = _G.TextManager():getText("qa_rule");
		elseif(_arg0 == "diceRule") then --骰子
			content = _G.TextManager():getText("dice_rule");
		elseif(_arg0 == "racehorse") then --赛马 
			content = _G.TextManager():getText("run_rule");
		elseif(_arg0 == "poker") then --人偶扑克
			content = _G.TextManager():getText("poke_rule");
		elseif(_arg0 == "guaguale") then --戳戳乐
			content = _G.TextManager():getText("guaguale_rule");
		elseif(_arg0 == "hatch") then --孵化系统
			content = _G.TextManager():getText("hatch_rule");
 		end
 		guizeshuoming_title:loadTexture(titleId);
		guizeRichText:setString(content);
		zqzs_guizeScroll:setInnerContainerSize(guizeRichText:getContentSize());
		_G.print("height = ".. guizeRichText:getContentSize().height .. " " .. zqzs_guizeScroll:getInnerContainerSize().height);
		if (guizeRichText:getContentSize().height < zqzs_guizeScroll:getInnerContainerSize().height) then 
			zqzs_guize:setPositionXY(0, zqzs_guizeScroll:getInnerContainerSize().height - guizeRichText:getContentSize().height);
		else
			zqzs_guize:setPositionXY(0, 0);
		end
		zqzs_guizeScroll:scrollToTop(0, false);
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "nandu_close" then 
		this:close();
	end 	
end

function exit()

end

