--- for zqy --！


local xiaozhushou_Layout = nil;

--对应事件的描述和图片id目前写死 这样子不好
local tip_logo = {5412,5407,5410,5409,5411,5406,5405,5405,5404,5408};
local tip_text = {_G.TextManager():getText("xiaozhushou1"),_G.TextManager():getText("xiaozhushou2"),_G.TextManager():getText("xiaozhushou3"),_G.TextManager():getText("xiaozhushou4"),
_G.TextManager():getText("xiaozhushou5"),_G.TextManager():getText("xiaozhushou6"),_G.TextManager():getText("xiaozhushou7"),_G.TextManager():getText("xiaozhushou8"),_G.TextManager():getText("xiaozhushou9"),
_G.TextManager():getText("xiaozhushou10")};

local rootNode;
function init()
	rootNode = this:getLayout();

	local layer = _G.UIManager():getUIViewByName("Item_xiaozhushou"):getLayout():findChildByName("itemLayout");
	xiaozhushou_Layout= _G.CTypeCast:cast_Layout(layer);

	xiaozhushou_List = _G.CTypeCast:findListView(rootNode, "xiaozhushou_List");

	assistant_tips = _G.CTypeCast:findText(rootNode, "assistant_tips");

	assistant_tips:setString(_G.TextManager():getText("assistant_tips"))
end

function onLuaEvent(_ue, _arg0, _arg1, _arg2)

	if _ue == _G.UE_SHOW then
		local str = _arg0;
		_G.print("--str:"..str);
		inindata(str);
		this:show();
	elseif _ue == _G.UE_HIDE then
		this:hide();
	elseif _ue == _G.UE_RECEIVE_BROADCAST then
		
	end

end



function inindata(_String)
	xiaozhushou_List:removeAllItems();
	xiaozhushou_List:jumpToTop();
	xiaozhushou_List:setScrollBarOpacity(0);
	if(_String == nil) then
		_G.print("is null");
		return;
	end

	-- 对字符串分解处理 主要为 事件名（用于事件跳转的标志）-类型（1或0 1：显示小助手内页 0：不显示） 
	local num = 10;

	--ios送审屏蔽活动
	if _G.ConfigManager():getResType() == 1 then
		num = 8;
	end

	local xiaozhushou_Arr = _G.split(_String, "-");			
		for i,v in _G.ipairs(xiaozhushou_Arr) do
			--if xiaozhushou_List ~= "" then  --控件 == “”？？？
				xiaozhushou_Arr[i] = v; 
			--end
		end
	local nums = 0
	for i = 1 , num do
		nums = i * 2;

		--什么意思。。。  14 = 7 * 2，表示第七项（星球完成），同理16表示第八项（星球空闲）
		if (xiaozhushou_Arr[14] == "1") and (xiaozhushou_Arr[16] == "1") and nums == 16 then     
			--为什么不处理
			--都是星球，只处理一次
		else
			if (xiaozhushou_Arr[nums] == "1") then
				local newLayout = xiaozhushou_Layout:clone();
				xiaozhushou_List:pushBackCustomItem(newLayout);

				local xiaoshouzhu_logo = _G.CTypeCast:findImageView(newLayout, "xiaoshouzhu_logo");
				local xiaoshouzhu_text = _G.CTypeCast:findText(newLayout, "xiaoshouzhu_text");
				local tiaozhuan_Btn = _G.CTypeCast:findButton(newLayout, "tiaozhuan_Btn"); 
				xiaoshouzhu_logo:loadTexture(""..tip_logo[i]);
				xiaoshouzhu_text:setText(""..tip_text[i]);
				tiaozhuan_Btn:setUserString("name", ""..xiaozhushou_Arr[nums - 1]);	
				_G.print("btnName:" .. xiaozhushou_Arr[nums - 1]);
			end
		end
	end
end



function onLoadJson(_result, _jsonString)

end

function onClick(_sender)
	local name = _sender:getName();
		_G.print("===========onClick name:"..name);
		if name == "xiaozhushou_close" then
			this:hide();
		end
end

function ListView_onTouch(_sender, _lastIndex, _curIndex, _touchSender)
	local name = _sender:getName();
	local curname = _touchSender:getUserString("name"); 
	_G.print("========================name:"..curname);
	if (name == "xiaozhushou_List") then
		--小助手跳转后，统一返回到主界面，否则看起来很混乱并且不好处理
		--local mainUI = _G.UIManager():getUIViewByName("main");
		--if(mainUI:isShow() == false) then
			_G.UIManager():hideAllUI();
			_G.UIManager():FireEvent(_G.UE_SHOW, "main");
		--end
		if curname == "duiwu" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "yingxiong_xiangqing");
			this:hide();
		elseif curname == "niudan" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "bianqiang_niudan");
			this:hide();
		elseif curname == "chengjiu" then
			_G.UIManager():FireEvent1s(_G.UE_SHOW, "chengjiu","jiangli");
			this:hide();
		elseif curname == "renwu" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "jiangli");
			this:hide();
		elseif curname == "maoxian" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "zhujiemian_tansuo");
			this:hide();
		elseif curname == "dianjinshou" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "dianjinshou");
			this:hide();
		elseif (curname == "xingqiu1") or (curname == "xingqiu2") or (curname == "xingqiu") then
			_G.UIManager():FireEvent2s(_G.UE_SHOW, "open", "0", "zhujiemian_xingqiushouwei");
			this:hide();
		elseif curname == "huodong" then
			_G.UIManager():FireEvent(_G.UE_SHOW, "huodong_yunyinghuodong");
			this:hide();
		elseif curname == "ronglu" then
			_G.UIManager():FireEvent1s(_G.UE_SHOW, "open", "zhujiemian_ronglu_hecheng");
			this:hide();
		end
	end
end