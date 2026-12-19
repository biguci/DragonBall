--- for zqy --！

-- 守矿已改版 可删除！！！！！！！！！


local mMineId;
local xingqiushouwei_text;
local id;

function init()
	_G.print("xingqiushouwei_init");
	xingqiushouwei_text = _G.RichText:create(xqsw_list_text);
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		id = _arg0;
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end

function onLoadJson(_result, _jsonString)
	_G.print("xingqiushouwei_onLoadJson");
	initdata(_jsonString);
end

function onClick(_sender)
	local name = _sender:getName();
	
	_G.print("===========onClick name:"..name);
		if name == "xqsw_jilu_closeBtn" then
			this:hide();
			_G.UIManager():FireEvent1s(_G.UE_SHOW, "open","zhujiemian_xingqiushouwei");
		elseif name == "xqsw_recond_btn" then
			xqsw_recond_onClick(_sender);
		end
end 
function initdata( _jsonString )
	-- body
	local content =_G.cjson.decode(_jsonString);
	_G.print("xingqiushouwei_onLoadJson  ".._jsonString);
	local mineId = content["id"]
    mMineId = mineId;
    local eventTab = content["events"]
    local str = ""

	 for k,v in _G.pairs(eventTab) do
    	local eventType = v["type"]
    	local desc = v["desc"]
	    if 0 == eventType then
	    	local strTmp = desc.."\n"
	    	str = str ..strTmp
	    end
	 end
	 xingqiushouwei_text:setText(""..str);
	 this:show();
end

function xqsw_recond_onClick() 
	_G.CPacketManager:sendC2SCmd("mine:takeReward:"..mMineId);
	_G.UIManager():FireEvent2s(_G.UE_SHOW, "reward", id, "zhujiemian_xingqiushouwei");
	this:hide();
end