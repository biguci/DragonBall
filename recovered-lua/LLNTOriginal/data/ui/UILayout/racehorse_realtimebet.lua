local rootNode;
local mBetNameTex
local tips = {};
local mRankListView;
local mRankItemlayer;
local mLoadArr = {};
function init()
	rootNode = this:getLayout();
	tips ={};
	tips[1] = _G.TextManager():getText("run_realtimebet") --"实时投注";
	mBetNameTex = _G.CTypeCast:findText(rootNode, "mBetNameTex");
	mBetNameTex:setString(tips[1]);
	
	mRankItemlistView = _G.CTypeCast:findListView(rootNode, "mRankListView");
	local mlayout = _G.UIManager():getUIViewByName("racehorse_realtimebet_item"):getLayout():findChildByName("itemLayout");
	mRankItemlayer = _G.CTypeCast:cast_Layout(mlayout);
	mLoadArr = {};
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then	
		--showHoresView();
		--this:show();
		local msg = "kursaal:race:openRealTimeStake";
		_G.sendC2SCmd(msg);
	elseif _ue == _G.UE_HIDE then
		this:close();
	end
end



function onLoadJson(_result, _jsonString)
	

	local content = _G.cjson.decode(_jsonString);
	if content == nil then
		return;
	end
    _G.print("racehorse_realtimebet=".._jsonString);
	mLoadArr = {};
	local queue =  content["Queue"];
	for k,v in _G.pairs(queue) do --遍历数组
	    mLoadArr[k] = {};
	    mLoadArr[k]["heroId"] = v["heroId"]
		mLoadArr[k]["precent"] = v["precent"];
	end
	showHoresView();
	this:show();
end



function onClick(_sender)
	local name = _sender:getName();
    if name == "mGamebtn_1" then --第一场
		--showHoresView();
    elseif name == "mGamebtn_2" then --第二场
	    --showHoresView();
    elseif name == "closeBtn" then --关闭
       this:close();
	end
	
end




 function showHoresView()
		mRankItemlistView:removeAllItems();
	    mRankItemlistView:jumpToTop();
		for k,v in _G.pairs(mLoadArr) do 
		  	local newLayout = mRankItemlayer:clone();
		    mRankItemlistView:pushBackCustomItem(newLayout);
			local heroId = v["heroId"];
			--mLoadArr[i]
			local precent = v["precent"]
			 local heroProp = _G.HeroTable():getItemById(heroId);
			local mHeroImg = _G.CTypeCast:findImageView(newLayout, "mHeroImg"); --
			_G.print("--------heroProp.fightIcon="..heroProp.headIcon);
			mHeroImg:loadTexture(heroProp.headIcon);
			local loadingBar =  _G.CTypeCast:findLoadingBar(newLayout, "mBetloadBar"); 
			local loadingBarly =  _G.CTypeCast:findLayout(newLayout, "loadingBarly");
			local nPercent = precent;
			loadingBar:setPercent(precent);
			local mRateText = _G.CTypeCast:findText(newLayout, "mRateText"); --
			mRateText:setString(precent.."%");
		end

 end



