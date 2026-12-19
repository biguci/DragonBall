local rootNode
local titleImg1
local titleImgTB = {}

local qiangStr = _G.TextManager():getText("worldmatch_qiang")
local jinStr = _G.TextManager():getText("worldmatch_jin")

local redColor = _G.SuperTools():createColor4B("ED2811")
local blueColor = _G.SuperTools():createColor4B("921AE4")

local pickList
local pickItem

local qiangPanel
local pickPanel

local rowItemNum = 6 --每行物品数量
local title1
local title2
local txtmodetip1
local txtmodetip2
local jintxt

function init()
	rootNode = this:getLayout();
	titleImgTB = {"20244", "20248", "20186"} --强ban模式=强者禁封，增强模式=天选之子，pick模式=天谴之人

	local layer = _G.UIManager():getUIViewByName("Item_worldmatch_mode"):getLayout():findChildByName("itemLayout");
	pickItem = _G.CTypeCast:cast_Layout(layer);

	titleImg1 = _G.CTypeCast:findImageView(rootNode, "titleImg1");
	pickList = _G.CTypeCast:findListView(rootNode, "pick_list");

	qiangPanel = _G.CTypeCast:findLayout(rootNode, "qiang_panel");
	pickPanel = _G.CTypeCast:findLayout(rootNode, "pick_panel");

	title1 = _G.CTypeCast:findText(rootNode, "title1");
	title2 = _G.CTypeCast:findText(rootNode, "title2");

	txtmodetip1 = _G.CTypeCast:findText(rootNode, "txtmodetip1");
	txtmodetip2 = _G.CTypeCast:findText(rootNode, "txtmodetip2");
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		--pick, 增强，强BAN模式
		_arg0 = _G.tonumber(_arg0)
		pickPanel:setVisible(_arg0 == 3)
		qiangPanel:setVisible(_arg0 ~= 3)
		if _arg0 == _G.WORLDMACTH_PICKMODE then  --pick
			txtmodetip2:setString(_G.TextManager():getText("jbs26"));
			title2:setString(_G.TextManager():getText("worldmath_pickdsc"));
		elseif _arg0 == _G.WORLDMACTH_INCMODE then  --增强
			txtmodetip1:setString(_G.TextManager():getText("jbs25"));
			title1:setString(_G.TextManager():getText("worldmath_zengqiandsc"))
			titleImg1:loadTexture(titleImgTB[_G.WORLDMACTH_INCMODE])  
		elseif _arg0 == _G.WORLDMACTH_QIANGMODE then  --抢ban
			txtmodetip1:setString(_G.TextManager():getText("worldmath_forbidhero"));
			title1:setString(_G.TextManager():getText("worldmath_qiangbandsc"));
			titleImg1:loadTexture(titleImgTB[_G.WORLDMACTH_QIANGMODE])
		end
		_G.print("--mode--curMatchMode----", _arg0)
		_G.sendC2SCmd("championships:pattern:".._arg0)
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end
end

function onLoadJson(_result, _jsonString)
	if(_jsonString == nil) then
		return;
	end
	_G.print("mode jsonString:" .. _jsonString);
	local content = _G.cjson.decode(_jsonString);

	if _G.tonumber(content.patternType) == _G.WORLDMACTH_PICKMODE then
		showItem1(content)
	else
		showItem2(content)
	end
end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btnok1" or name == "btnok2" then
		this:hide()
	end
end

--增强，抢ban模式
function showItem2(data)
	local itemWidget = {}
	for i=1,5 do
		itemWidget[i] = {}
		itemWidget[i].herobg = _G.CTypeCast:findImageView(rootNode, "herobg"..i);
		itemWidget[i].heroicon = _G.CTypeCast:findImageView(rootNode, "heroicon"..i);
		itemWidget[i].herokuan = _G.CTypeCast:findImageView(rootNode, "herokuan"..i);
		itemWidget[i].txtmode = _G.CTypeCast:findImageView(rootNode, "txtmode"..i);
		itemWidget[i].herobg:setVisible(false)
	end

	local modTxt,modTxtColor,modIcon = _G.getCurWorldmatchModTxtAndColorByMod(_G.tonumber(data.patternType))
	for k,v in _G.pairs(itemWidget) do
		
		itemWidget[k].txtmode:loadTexture(modIcon)
	end

	for k,v in _G.pairs(data.heros) do
		itemWidget[k].herobg:setVisible(true)
		local iconId = _G.HeroTable():getItemById(v.heroId).photoId;
		itemWidget[k].herobg:loadTexture(_G.itemBackgroundMap[v.star])
		itemWidget[k].heroicon:loadTexture(iconId)
		itemWidget[k].herokuan:loadTexture(_G.itemKuangMap[v.star])
	end
end

--pick模式,会显示多个
function showItem1(data)
	pickList:removeAllItems();
	local colNum = 6;
	for k,v in  _G.pairs(data.heros) do
		local num = k - 1
		local row = num / colNum;
		local col = _G.SuperTools():rem(num, colNum);
		local needItem = nil;
		local newLayout = nil;
		if col == 0 then
		    newLayout =  _G.SuperTools():buildArrangeLayout(pickItem,colNum,colNum);
			pickList:pushBackCustomItem(newLayout);				
			needItem = newLayout:getChildByName("0");
		else
			needItem = pickList:getItem(row):getChildByName(""..col);
			needItem:setVisible(true);
		end
		local qiangImg = _G.CTypeCast:findImageView(needItem, "qiangImg");
		local herobg = _G.CTypeCast:findImageView(needItem, "herobg");
		local heroicon = _G.CTypeCast:findImageView(needItem, "heroicon");
		local herokuan = _G.CTypeCast:findImageView(needItem, "herokuan");
		
		local iconId = _G.HeroTable():getItemById(v.heroId).photoId;
		herobg:loadTexture(_G.itemBackgroundMap[v.star])
		heroicon:loadTexture(iconId)
		herokuan:loadTexture(_G.itemKuangMap[v.star])
		
		local modTxt,modTxtColor,modIcon = _G.getCurWorldmatchModTxtAndColorByMod(_G.tonumber(data.patternType))
		qiangImg:loadTexture(modIcon)
	end
end