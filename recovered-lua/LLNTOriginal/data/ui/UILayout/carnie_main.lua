--[[
	游乐场主界面
--]]
local poker_red
local dice_red
local run_red

function init()
	local rootNode = this:getLayout();
	
	local poker_txt = _G.CTypeCast:findText(rootNode, "poker_txt");
	local dice_txt = _G.CTypeCast:findText(rootNode, "dice_txt");
	local run_txt = _G.CTypeCast:findText(rootNode, "run_txt");

	poker_red = _G.CTypeCast:findImageView(rootNode, "poker_red");
	dice_red = _G.CTypeCast:findImageView(rootNode, "dice_red");
	run_red = _G.CTypeCast:findImageView(rootNode, "run_red");

	-- BO POKER khoi Khu Vui Choi (chi con Xuc Xac + Dua): an ca nut, chu va cham do.
	local btn_poker = _G.CTypeCast:findButton(rootNode, "btn_poker");
	if btn_poker ~= nil then
		btn_poker:setVisible(false);
		btn_poker:setEnabled(false);
	end
	poker_txt:setVisible(false);

	poker_red:setVisible(false)
	dice_red:setVisible(_G.CARNIE_RED[2] > 0)
	run_red:setVisible(_G.CARNIE_RED[3] > 0)

	poker_txt:setString(_G.TextManager():getText("poke"))
	dice_txt:setString(_G.TextManager():getText("shaizi"))
	run_txt:setString(_G.TextManager():getText("run"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)
	if _ue == _G.UE_SHOW then
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	end

end

function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
	if name == "btn_dice" then  --骰子
		_G.UIManager():FireEvent(_G.UE_SHOW, "dice_play");
		this:hide()
	elseif name == "btn_run" then 	--赛跑
       	_G.UIManager():FireEvent(_G.UE_SHOW, "racehorse_main");
		this:hide()
	elseif name == "close_Btn" then
		local srcUIName = this:getUserString("SrcUIName", true);
		if(srcUIName ~= nil) then
			_G.UIManager():FireEvent(_G.UE_SHOW, srcUIName);
		end
		this:hide()
	end
end
