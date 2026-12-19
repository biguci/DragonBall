local rootNode;
local mBuyItem = {};
local mbuyNumber = 0; --下注钻石数量
local mbuyNumberTxt;
local mCurNumberTxt;
local mRodItemlistView;
local mRodItemlayer;
local mlastTouchIndex =0;
local tips = {};
local xiazhutypeText;
local heroArr = {};
local betArr ={};
local betObbsText; -- 当前赔率
--local spineArr ={};
local curHeroId;
local yr_mainDes_txt;
function init()
	rootNode = this:getLayout();
	mBuyItem = {};
	mBuyItem[1]= 1;
	mBuyItem[2] = 10;
	mBuyItem[3] = 50;
	buyNumber = 0;
	mbuyNumberTxt = _G.CTypeCast:findText(rootNode, "yr_buyNumber_txt");
	mCurNumberTxt = _G.CTypeCast:findText(rootNode, "yr_CurNumber_txt");
	mRodItemlistView = _G.CTypeCast:findListView(rootNode, "item_ListView");
	local mlayout = _G.UIManager():getUIViewByName("racehores_item"):getLayout():findChildByName("itemlayout");
	mRodItemlayer = _G.CTypeCast:cast_Layout(mlayout);
	tips ={};
	tips[1] = _G.TextManager():getText("run_xiazhu_tips1") --"钻石不足，是否前往充值?"; 
	tips[2] = _G.TextManager():getText("run_xiazhu_tips2") --"请选择下注金额"; 
	--tips[3] = _G.TextManager():getText("run_xiazhu_tips3") --"是否确认花费XX钻石下注XX？"; 
	tips[4] = _G.TextManager():getText("run_xiazhu_tips4") --"本次下注:";
    tips[5] = _G.TextManager():getText("run_xiazhu_tips5") --"选择下注";	
	tips[6] = _G.TextManager():getText("run_xiazhuxianzhi") --"每次最高下注金额为1000钻石";
	
	xiazhutypeText = _G.CTypeCast:findText(rootNode, "xiazhutypeText"); --下注类型
	xiazhutypeText:setString(tips[4]);
	betObbsText = _G.CTypeCast:findText(rootNode, "betObbsText"); --当前赔率
	yr_mainDes_txt = _G.CTypeCast:findText(rootNode, "yr_mainDes_txt"); --
	yr_mainDes_txt:setString(tips[5]);
	
	heroArr = {};
	betArr = {};
	--spineArr = {};
	--for i=1,4 do
	   --spineArr[i] = _G.CTypeCast:findImageView(rootNode, "spine_"..i); --选中
	--end
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2, _arg3)

	if _ue == _G.UE_SHOW then
          --local content = _G.cjson.decode(_arg0);
		 -- _G.print("--- racehorse_xiazhu - ".._arg0);

		
	elseif _ue == _G.UE_HIDE then
		   this:close();
	elseif _ue == _G.UE_SHOW2 then
	
	elseif _ue == _G.UE_UPDATE then
	     _G.print("mbuyNumber="..mbuyNumber);
		 _G.print("curHeroId="..curHeroId);
	     local msg = "kursaal:race:betConfirm:"..mbuyNumber..":"..curHeroId;    --确定下注
		 _G.sendC2SCmd(msg);
		 --_G.UIManager():FireEvent(_G.UE_SHOW2, "racehorse_main");
		 _G.UIManager():FireEvent1s(_G.UE_UPDATE,"hideBtnKey","racehorse_main")
		 this:close();
	end
end






function onClick(_sender)
	local name = _sender:getName();
	--_G.print("name : "..name);
	if name == "yr_buy_closeBtn"  then
		--_G.UIManager():FireEvent(_G.UE_SHOW2, "racehorse_main");
		_G.UIManager():FireEvent1s(_G.UE_UPDATE,"showBtnKey","racehorse_main")
		onCloseUi(); 
	elseif name =="yes_btn" then --确定下注;

			local zuanshi = _G.UserManager():getRmb(); -- 钻石
			if mbuyNumber <= 0 then --选择下注金额
			   _G.UIManager():FireEvent3s(_G.UE_SHOW, tips[2], "", "", "tanchukuang");
			   return;
			end
			if mbuyNumber > zuanshi then --钻石不足
			  _G.UIManager():FireEvent3s(_G.UE_SHOW, tips[1], "", "NoRmbKey", "racehorse_tanchukuang");
			else --确定
			 local heroData = _G.HeroTable():getItemById(curHeroId);
			 -- local colorStart = "#548b14";
			 -- local colorEnd = "#7B2A2A";
			 local zuanStr = _G.TextManager():getText("diamond");
			 local zuanStr2 = _G.TextManager():getText("dice_xiazhu");
			_G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("run_xiazhu_tips3")..mbuyNumber..zuanStr..zuanStr2..heroData.name.."?", "", "xiaZhuBtnKey", "racehorse_tanchukuang");
			 -- _G.UIManager():FireEvent3s(_G.UE_SHOW, _G.TextManager():getText("run_xiazhu_tips3")..colorStart..mbuyNumber..colorEnd..zuanStr..zuanStr2..colorStart..heroData.name..colorEnd.."?", "", "xiaZhuBtnKey", "racehorse_tanchukuang");
			 --local msg = "kursaal:race:betConfirm";   
		    --_G.sendC2SCmd(msg);
			 --onCloseUi();
			end
		   
	else
      if _G.SuperTools():hasTag(name, "reduceRmb") == true then  --减
	     local index = _G.SuperTools():getNumByWidgetName(name, "_");
		-- _G.print("-------index1="..index);
		 if _G.tonumber(mbuyNumber) <=0 then
		      return;
		 end
		 
		local nTember = mbuyNumber- mBuyItem[index];
		if nTember < 0 then
		   mbuyNumber = 0;
		else
		   mbuyNumber = mbuyNumber- mBuyItem[index];
		end
		setCurRmb(mbuyNumber);
	  end
	  
	  if _G.SuperTools():hasTag(name, "addRmb") == true then  --加
	     local index = _G.SuperTools():getNumByWidgetName(name, "_");
		 --_G.print("-------index2="..index);
		 if _G.tonumber(mbuyNumber) >= 1000 then
		      _G.UIManager():FireEvent3s(_G.UE_SHOW, tips[6], "", "", "tanchukuang");
			  return;
		 end
		 
		local nTember = mbuyNumber + mBuyItem[index];
		if nTember >= 1000 then
		   mbuyNumber = 1000;
		else
		   mbuyNumber = mbuyNumber + mBuyItem[index];
		end
		 setCurRmb(mbuyNumber);
	  end
	end
   

end

function onLoadJson(_result, _jsonString)
	

	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end

	_G.print("--- racehorse_xiazhu - ".._jsonString);
	 --local hero1 =  content["hero1"];
	 --local hero2 =  content["hero1"];
	 --local hero3 =  content["hero1"];
	 --local hero4 =  content["hero1"];
	 local nType = content["type"];
	 if nType == 1 then --普通数据
	    _G.UIManager():FireEvent1s(_G.UE_UPDATE,"hideBtnKey","racehorse_main");
	    heroArr = {};
	    betArr = {};
	    local hero =  content["hero"];
	    for k,v in _G.pairs(hero) do --遍历数组
	       --_G.print("k =="..k);
	       heroArr[k] = v["heroId"];
		   betArr[k] = v["odds"];
	    end

       curHeroId = heroArr[1];
	   setCurRmb(0);
	   showHoresView();
	   this:show();
	elseif nType == 2 then --通知显示下注按钮
	  -- _G.UIManager():FireEvent(_G.UE_SHOW2, "racehorse_main");
	  --_G.UIManager():FireEvent1s(_G.UE_UPDATE,"hideBtnKey","racehorse_main");
	  --return;
	end
	 
end

function onTouch(_sender, _type)
  local name = _sender:getName();
 -- _G.print("name="..name);
  
end

function onCloseUi()
		this:close();
 end

function setCurRmb(_count)
    mbuyNumber = _count;
    mbuyNumberTxt:setString(_count);
    mCurNumberTxt:setString(_count);
end
 
function showHoresView() --展示赛马界面
    mRodItemlistView:removeAllChildren();
	local sxItemNum = 0;
	local colNum = 4;
	for i=1,4 do
			sxItemNum = sxItemNum + 1;
			local row = (sxItemNum-1) / colNum;    --行           (0,0) (                                        -- 行
			local col = _G.SuperTools():rem(sxItemNum-1, colNum); --列
			local needItem;
			if col == 0 then				
				local newLayout = _G.SuperTools():buildArrangeLayout(mRodItemlayer, colNum, 1);
				mRodItemlistView:pushBackCustomItem(newLayout);
				needItem = newLayout:getChildByName("0");
				
			else
				needItem = mRodItemlistView:getItem(row):getChildByName(""..col);
				needItem:setVisible(true);
			end	

			local item_background_s = _G.CTypeCast:findImageView(needItem, "item_background_s"); --选中
			--local item_background = _G.CTypeCast:findImageView(needItem, "item_background"); 
			local namebg_s = _G.CTypeCast:findImageView(needItem, "namebg_s"); 
			--local namebg = _G.CTypeCast:findImageView(needItem, "namebg");
			
			--local heroData = _G.HeroTable():getItemById(heroArr[i]);
			local item_Name = _G.CTypeCast:findText(needItem, "item_Name"); --名称
			local item_icon = _G.CTypeCast:findImageView(needItem, "item_icon"); --icon
			_G.print("-------Start----------");
			_G.print("heroId="..heroArr[i]);
			local heroData = _G.HeroTable():getItemById(heroArr[i]);
		    --local animationId = heroData.animationId;            -- 英雄spine id
	        --_G.SuperTools():displaySpine(spineArr[i], ""..animationId, "idle", 0.8,_G.SPINE_SHOW_RaceJiesuan,true);
			item_icon:loadTexture(heroData.photoId)
			_G.print("pictureId="..heroData.photoId);
			_G.print("-------END----------");
			item_Name:setString(heroData.name);
			
			if col==0 and row==0 then --默认显示选择第一个
			    mlastTouchIndex = 0;
			   --item_kuang:setVisible(true); --41299
			    item_background_s:setVisible(true); 
				namebg_s:setVisible(true);
				--item_background:setVisible(false);
                --namebg:setVisible(false);	
			  -- curRodNewId = v;
			  	setCurBetObbs(1);
			else
			   --item_kuang:setVisible(false); --41299
			   item_background_s:setVisible(false);
			   namebg_s:setVisible(false);
			   --item_background:setVisible(true); 
               --namebg:setVisible(true);			   
			end
	end

	mRodItemlistView:jumpToTop();
	--//
 end

 function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
    _G.print("ListView_onTouch");
    --_G.print("ListView_onTouch _lastIndex = ".._lastIndex);
	--_sender 对应list , _touchSender 对应点中的控件 
    local name = _sender:getName();
	if name == "item_ListView" then --鱼竿
		--selectItem(_curIndex);
		tips_onClick( _sender, _curIndex,_lastIndex, _touchSender);
	end
end

local yx_rol = 4;
function tips_onClick( _sender, _curIndex,_lastIndex, _touchSender)
	-- body
	--local _curId = mRodItemlistView:getItem(_curIndex);
	local MyIndex =_touchSender:getUserString("MyIndex");
	local index = _curIndex*yx_rol+MyIndex;
	local needItem = mRodItemlistView:getItem(_curIndex):getChildByName(MyIndex);
	--local id = needItem:getUserString("id");

	--隐藏上一个选择框
	local lastRow = _G.math.floor(mlastTouchIndex / yx_rol);    --行                                                    -- 行
	local lastCol = _G.SuperTools():rem(mlastTouchIndex, yx_rol); --列
	local lastNeedItem = mRodItemlistView:getItem(lastRow):getChildByName(""..lastCol); --隐藏上一个选择框
	local l_item_background_s = _G.CTypeCast:findImageView(lastNeedItem, "item_background_s"); --选中
	local l_namebg_s = _G.CTypeCast:findImageView(lastNeedItem, "namebg_s"); --选中
	l_item_background_s:setVisible(false);
	l_namebg_s:setVisible(false);
	
	local item_background_s = _G.CTypeCast:findImageView(needItem, "item_background_s"); --选中
	local namebg_s = _G.CTypeCast:findImageView(needItem, "namebg_s"); --选中
	namebg_s:setVisible(true);
	item_background_s:setVisible(true);

	mlastTouchIndex = index;
	_G.print("index="..index);
	curHeroId = heroArr[_G.tonumber(index)+1]
	setCurBetObbs(_G.tonumber(index)+1);
    --setCurRmb(0);
end

function setCurBetObbs(_index)
   betObbsText:setString(""..betArr[_index]);
end
