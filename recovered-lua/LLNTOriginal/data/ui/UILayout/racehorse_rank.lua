local rootNode;
local mRankNameText
local mNameListText
local mRewardListText
local mGameText_1
local mGameText_2
local tips ={};

local mRankItemlistView;
local mRankItemlayer
local join_lm;
local join_lm_enable;
local creat_lm
local creat_lm_enable;
local mLoadFirstMessage = {};
local mLoadSecondMessage = {};
local jrlm_title;

local Selcolor = _G.SuperTools():createColor4B("FFFF00")  --亮
local unSelcolor = _G.SuperTools():createColor4B("BFBFBF")	--黑

function init()
	rootNode = this:getLayout();
	
	tips = {};
	tips[1] =  _G.TextManager():getText("run_rank_tips1")  --"第一场";
	tips[2] =  _G.TextManager():getText("run_rank_tips2")  --"第二场";
	tips[3] =  _G.TextManager():getText("run_rank_tips3")  --"排名";
	tips[4] =  _G.TextManager():getText("run_rank_tips4")  --"玩家姓名";
	tips[5] =  _G.TextManager():getText("run_rank_tips5")  --"获利情况";
	tips[6] =  _G.TextManager():getText("run_rank_tips6")  --"最佳玩家";
	
	mRankNameText = _G.CTypeCast:findText(rootNode, "mRankNameText");
	    mRankNameText:setString(tips[3]);
	mNameListText = _G.CTypeCast:findText(rootNode, "mNameListText");
	    mNameListText:setString(tips[4]);
	mRewardListText = _G.CTypeCast:findText(rootNode, "mRewardListText");
	    mRewardListText:setString(tips[5]);
	mGameText_1 = _G.CTypeCast:findText(rootNode, "mGameText_1");
	    mGameText_1:setString(tips[1]);
	mGameText_2 = _G.CTypeCast:findText(rootNode, "mGameText_2");
	    mGameText_2:setString(tips[2]);
	jrlm_title = _G.CTypeCast:findText(rootNode, "jrlm_title");
	   jrlm_title:setString(tips[6]);
	   
	mRankItemlistView = _G.CTypeCast:findListView(rootNode, "mRankListView");
	local mlayout = _G.UIManager():getUIViewByName("racehorse_rank_item"):getLayout():findChildByName("itemLayout");
	mRankItemlayer = _G.CTypeCast:cast_Layout(mlayout);
	join_lm = _G.CTypeCast:findButton(rootNode, "join_lm");
	join_lm_enable = _G.CTypeCast:findImageView(rootNode,"join_lm_enable")
	
	creat_lm = _G.CTypeCast:findButton(rootNode, "creat_lm");
	creat_lm_enable = _G.CTypeCast:findImageView(rootNode,"creat_lm_enable")
	mLoadFirstMessage = {};
	mLoadSecondMessage ={};
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then	
		--showHoresView();
		local msg = "kursaal:race:openBestPlayerUi";
		_G.sendC2SCmd(msg);
		--this:show();
	elseif _ue == _G.UE_HIDE then
		this:close();
	end
end



function onLoadJson(_result, _jsonString)
	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end
	_G.print("racehores_rank=".._jsonString);
	local firstBestPlayer = content["firstBestPlayer"];
	local SecondBestPlayer = content["SecondBestPlayer"];
	mLoadFirstMessage ={};
	mLoadSecondMessage ={};
	for k,v in _G.pairs(firstBestPlayer) do
       mLoadFirstMessage[k] = {};
	   mLoadFirstMessage[k]["name"] = v["name"];
	   mLoadFirstMessage[k]["bobo"] = v["bobo"];
	   mLoadFirstMessage[k]["rmb"] = v["rmb"];
	end	
	
	for k,v in _G.pairs(SecondBestPlayer) do
       mLoadSecondMessage[k] = {};
	   mLoadSecondMessage[k]["name"] = v["name"];
	   mLoadSecondMessage[k]["bobo"] = v["bobo"];
	   mLoadSecondMessage[k]["rmb"] = v["rmb"];
	end	
	
    showHoresView(1);
	join_lm:setEnabled(false);
	creat_lm:setEnabled(true)
	mGameText_1:setTextColor(Selcolor)
	mGameText_2:setTextColor(unSelcolor)
	join_lm_enable:setVisible(true)
	creat_lm_enable:setVisible(false)

	this:show();
end

function onClick(_sender)
	local name = _sender:getName();
    if name == "join_lm" then --第一场
		showHoresView(1);
		join_lm:setEnabled(false);
		creat_lm:setEnabled(true)
		mGameText_1:setTextColor(Selcolor)
		mGameText_2:setTextColor(unSelcolor)
		join_lm_enable:setVisible(true)
		creat_lm_enable:setVisible(false)
    elseif name == "creat_lm" then --第二场
	    showHoresView(2);
		join_lm:setEnabled(true);
		creat_lm:setEnabled(false);
		join_lm_enable:setVisible(false)
		creat_lm_enable:setVisible(true)
		mGameText_1:setTextColor(unSelcolor)
		mGameText_2:setTextColor(Selcolor)
    elseif name == "closeBtn" then --关闭
       this:close();
	end
	
end




 function showHoresView(_type)
		mRankItemlistView:removeAllItems();
	    mRankItemlistView:jumpToTop();
		local showMessArr = {};
		if _type == 1 then
		   showMessArr = mLoadFirstMessage;
		elseif _type == 2 then
		   showMessArr = mLoadSecondMessage;
		end
		_G.print("-----------creat_lm");
		for k,v in _G.pairs(showMessArr) do
		    _G.print("-----------name:"..v["name"]);
		    local newLayout = mRankItemlayer:clone();
		    mRankItemlistView:pushBackCustomItem(newLayout);
			local rank = _G.CTypeCast:findText(newLayout, "rank"); --
			local col = _G.SuperTools():rem(k, 2);  
			local color = "#DD2929"; --红
            if col == 0 then
			   color = "#20923A"; --绿
            end
            rank = _G.RichText:create(rank, true);			
			rank:setText(color..k);
			local name = _G.CTypeCast:findText(newLayout, "name"); --
			name:setString(v["name"]);
			local mReward = _G.CTypeCast:findText(newLayout, "mReward"); --
			mReward:setString(v["rmb"]);
		end
		

 end



