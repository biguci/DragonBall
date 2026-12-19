--- for zqy --！


local mail_tb = {}
local mail_number = {}
local mail_bg = {}
local mail_Icon = {}
local fujian = {}
local fujiank = {}
local fujianb = {}
local fujian_num = {}
local fujian_tip = {}
local emailIdSee
local flag;
local mailRichText = nil;

local rootNode
local mail_content_Text
local youjian_listView
local mail_title_Text
local yx_get

function init()
	rootNode = this:getLayout()
	mail_content_Text = _G.CTypeCast:findText(rootNode, "mail_content_Text");
	youjian_listView = _G.CTypeCast:findScrollView(rootNode, "youjian_listView");
	mail_title_Text = _G.CTypeCast:findText(rootNode, "mail_title_Text");
	yx_get = _G.CTypeCast:findButton(rootNode, "yx_get");
	accessory_txt = _G.CTypeCast:findText(rootNode, "accessory_txt");

	if(mailRichText == nil) then
		mailRichText = _G.RichText:create(mail_content_Text);
	end

	mail_Icon[0]="5044" 
	mail_Icon[1]="5030"	
	mail_Icon[2]="5031"	
	mail_Icon[3]="5203" 
	mail_Icon[4]="5264" 
	mail_Icon[5]="5263" 
	mail_Icon[6]="5286"
	mail_Icon[7]="5510"
--	mail_Icon[8]="5032"

	mail_tb[0] = _G.CTypeCast:findImageView(rootNode, "mail_tb0");
	mail_tb[1] = _G.CTypeCast:findImageView(rootNode, "mail_tb1");
	mail_tb[2] = _G.CTypeCast:findImageView(rootNode, "mail_tb2");
	mail_tb[3] = _G.CTypeCast:findImageView(rootNode, "mail_tb3");

	mail_number[0] = _G.CTypeCast:findTextBMFont(rootNode, "mail_number0");
	mail_number[1] = _G.CTypeCast:findTextBMFont(rootNode, "mail_number1");
	mail_number[2] = _G.CTypeCast:findTextBMFont(rootNode, "mail_number2");
	mail_number[3] = _G.CTypeCast:findTextBMFont(rootNode, "mail_number3");

	mail_bg[0] = _G.CTypeCast:findImageView(rootNode, "mail_bg0");
	mail_bg[1] = _G.CTypeCast:findImageView(rootNode, "mail_bg1");
	mail_bg[2] = _G.CTypeCast:findImageView(rootNode, "mail_bg2");
	mail_bg[3] = _G.CTypeCast:findImageView(rootNode, "mail_bg3");

	fujian[0] = _G.CTypeCast:findImageView(rootNode, "fujian0");
	fujian[1] = _G.CTypeCast:findImageView(rootNode, "fujian1");
	fujian[2] = _G.CTypeCast:findImageView(rootNode, "fujian2");
	fujian[3] = _G.CTypeCast:findImageView(rootNode, "fujian3");
	fujiank[0] = _G.CTypeCast:findImageView(rootNode, "fujiank0");
	fujiank[1] = _G.CTypeCast:findImageView(rootNode, "fujiank1");
	fujiank[2] = _G.CTypeCast:findImageView(rootNode, "fujiank2");
	fujiank[3] = _G.CTypeCast:findImageView(rootNode, "fujiank3");
	fujianb[0] = _G.CTypeCast:findImageView(rootNode, "fujianb0");
	fujianb[1] = _G.CTypeCast:findImageView(rootNode, "fujianb1");
	fujianb[2] = _G.CTypeCast:findImageView(rootNode, "fujianb2");
	fujianb[3] = _G.CTypeCast:findImageView(rootNode, "fujianb3");
	fujian_num[0] = _G.CTypeCast:findTextBMFont(rootNode, "fujian_num0");
	fujian_num[1] = _G.CTypeCast:findTextBMFont(rootNode, "fujian_num1");
	fujian_num[2] = _G.CTypeCast:findTextBMFont(rootNode, "fujian_num2");
	fujian_num[3] = _G.CTypeCast:findTextBMFont(rootNode, "fujian_num3");
	fujian_tip[0] = _G.CTypeCast:findLayout(rootNode, "fujian_tip0");
	fujian_tip[1] = _G.CTypeCast:findLayout(rootNode, "fujian_tip1");
	fujian_tip[2] = _G.CTypeCast:findLayout(rootNode, "fujian_tip2");
	fujian_tip[3] = _G.CTypeCast:findLayout(rootNode, "fujian_tip3");

	emailIdSee = "-1";

	accessory_txt:setString(_G.TextManager():getText("accessory"))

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
	
	tc_yjxx_clear();

	initdata(_jsonString);
	
end

function initdata(_jsonString)
	-- body
	_G.print("===========_jsonString:".._jsonString);

	local pageInfo = _G.cjson.decode(_jsonString);
	if pageInfo == nil then
		return;
	end

	local nr_size = _G.string.len(pageInfo["nr"])
	_G.print("------------nr_size:"..nr_size)
	local e_type = pageInfo["lx"];
	emailIdSee = pageInfo["yjid"];
	mail_title_Text:setText(""..pageInfo["bt"]);
	--mail_content_Text:setText(""..pageInfo["nr"]);
	mailRichText:setString("" .. pageInfo["nr"]);
	youjian_listView:setInnerContainerSize(mailRichText:getContentSize());
	if (mailRichText:getContentSize().height < youjian_listView:getInnerContainerSize().height) then 
		mail_content_Text:setPositionXY(0, youjian_listView:getInnerContainerSize().height - mailRichText:getContentSize().height);
	else
		mail_content_Text:setPositionXY(0, 0);
	end
	youjian_listView:scrollToTop(0, false);

	local yxb = pageInfo["yxb"];
	local tl = pageInfo["tl"];
	local zs = pageInfo["zs"];
	local ts = pageInfo["dsb"];
	local hz = pageInfo["hz"];
	local gachapon = pageInfo["gachapon"];
	local devote = pageInfo["devote"];
	local heroId = pageInfo["heroId"];
	local heroStar = pageInfo["star"];
	local peaceHz = pageInfo["peaceHz"];
	local endIcon = 0;

	local Visible_num = 0;
	local YouJian_ItemArr = {};
	local itemarr = {};
	YouJian_ItemArr[0] = yxb;														--金币
	YouJian_ItemArr[1] = zs;														--钻石
	YouJian_ItemArr[2] = tl;														--体力
	YouJian_ItemArr[3] = devote;													--公会贡献
	YouJian_ItemArr[4] = ts;														--斗士币
	YouJian_ItemArr[5] = gachapon;													--虚空领地积分
	YouJian_ItemArr[6] = hz;														--徽章
	YouJian_ItemArr[7] = peaceHz;													--和平徽章
	YouJian_ItemArr[8] = heroId;													--英雄id
	YouJian_ItemArr[9] = heroStar;													--英雄星级
	

	local num_item = 0;
	for loop = 0 ,7 do 																--对常用货币类的处理
		if YouJian_ItemArr[loop] ~= nil then
			mail_bg[Visible_num]:setVisible(true);
			mail_tb[Visible_num]:setVisible(true);
			mail_number[Visible_num]:setText(""..YouJian_ItemArr[loop]);
			mail_tb[Visible_num]:loadTexture(""..mail_Icon[loop]);
			Visible_num = Visible_num + 1 ;
			_G.print("---Visible_num:"..Visible_num.."---loop:"..loop);
			num_item = num_item + 1;
		end

		if Visible_num >= 2 then 													--只显示前两项货币
			break;
		end
	end

	local a = 0; 
	if YouJian_ItemArr[8] ~= nil and YouJian_ItemArr[9] ~= nil then 				--显示英雄于道具栏
		local heroData = _G.HeroTable():getItemById(YouJian_ItemArr[8]);
		local kuangIcon = _G.getPinjieColor(YouJian_ItemArr[9]);
		local bgIcon = _G.getPinjieBackground(YouJian_ItemArr[9]);
		local photoId =  heroData.photoId;

		fujian[0]:setVisible(true);
		fujiank[0]:setVisible(true);
		fujianb[0]:setVisible(true);
		fujian_tip[0]:setVisible(true);

		fujian[0]:loadTexture(""..photoId);
		fujiank[0]:loadTexture(""..kuangIcon);
		fujianb[0]:loadTexture(""..bgIcon);

		fujian_num[0]:setText("x1");
		fujian_tip[0]:setUserString("id", ""..YouJian_ItemArr[8].."-"..YouJian_ItemArr[9]);

		a = 1;
	end

	local itemArray = pageInfo["items"];
	local itemLen = #itemArray;
	if itemLen >= 4 then
		itemLen = 4 - a;
	end

	if itemLen ~= nil then 																--显示道具
		for loop = 1,itemLen do
			local info = itemArray[loop];
			local id = _G.tonumber(info["id"]);
			local num = _G.tonumber(info["sl"]);
			--id = _G.ItemTable():getItemById();
			fujian[loop - 1 + a]:setVisible(true);
			fujiank[loop - 1 + a]:setVisible(true);
			fujianb[loop - 1 + a]:setVisible(true);
			fujian_tip[loop - 1 + a]:setVisible(true);

			local itemBase = _G.ItemTable():getItemById(id);
			local photoId = itemBase.photoId;
			local starLv = itemBase.startLv;
			local kuangIcon = _G.getPinjieColor(starLv);
			local bgIcon = _G.getPinjieBackground(starLv);

			fujian[loop - 1 + a]:loadTexture(""..photoId);
			fujiank[loop - 1 + a]:loadTexture(""..kuangIcon);
			fujianb[loop - 1 + a]:loadTexture(""..bgIcon);

			fujian_num[loop - 1 + a]:setText("x"..num);
			fujian_tip[loop - 1 + a]:setUserString("id", ""..id);
		end
	end

	if itemLen == 0 and num_item == 0 and a == 0 then
		yx_get:setVisible(false);
		flag = 0 ;
	else
		yx_get:setVisible(true);
		flag = 1 ;
	end

	youjian_listView:scrollToTop(0, false);
	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
	_G.print("===========onClick name:"..name);
	if name == "yx_bg_0" then
		if flag == 0 then
			yx_get_onClick();
		end
		mailRichText = nil;	
		--_G.UIManager():FireEvent(_G.UE_SHOW, "youxiang");
		this:close();
	elseif name == "yx_get" then
		yx_get_onClick()
	elseif name == "fujian_tip0" or name == "fujian_tip1" or name == "fujian_tip2" or name == "fujian_tip3" then
		yx_fujian_tip(_sender);
	end
end

function yx_get_onClick()
	-- body
	if emailIdSee ~= "-1" then
		_G.CPacketManager:sendC2SCmd("mail:extract:"..emailIdSee);
		_G.SuperTools():showDamper_Net(true);
	end
	this:hide();
end

function tc_yjxx_clear()		--清除数据
	-- body
	for loop = 0,3 do
		mail_bg[loop]:setVisible(false);
		mail_tb[loop]:setVisible(false);
		mail_number[loop]:setText("");
	end
	
	for loop = 0,3 do
		fujian[loop]:setVisible(false);
		fujiank[loop]:setVisible(false);
		fujianb[loop]:setVisible(false);
		fujian_tip[loop]:setVisible(false);
		fujian_num[loop]:setText("");
	end
	mail_title_Text:setText("");
	mail_content_Text:setText("");
end

function yx_fujian_tip(_sender)
	local id = _sender:getUserString("id");
	_G.print("=========== id:"..id);

	local item_tip = _G.split(id, "-");			
	for i,v in _G.ipairs(item_tip) do
		item_tip[i] = v; 
	end

	if item_tip[2] ==nil then
		_G.UIManager():FireEvent1s(_G.UE_SHOW, item_tip[1] , "tanchu_tips");
	else
		_G.UIManager():FireEvent2s(_G.UE_SHOW, item_tip[1] , item_tip[2] , "tanchu_tips");
	end
end

function exit()
	mailRichText = nil;
end	