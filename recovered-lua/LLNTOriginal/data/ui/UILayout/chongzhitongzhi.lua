--- for zqy --！
function init()
	
end

function onLoadJson(_result, _jsonString)
    if(_jsonString == nil) then
		return;
	end

	_G.print("jsonString2:" .. _jsonString);
	 local content = _G.cjson.decode(_jsonString);
	 --完成充值下发道具时候，发送消息到Android用以统计 Start

    	nUuid = content["uuid"]
		nGoodsID = content["id"]
		nPrice = content["price"] 
        nPayType = content["type"]  	
        nOrderId = content["orderId"]  		
		_G.print("nUuid:" .. nUuid);
		_G.print("goodsID:" .. nGoodsID);
		_G.print("nPrice:" .. nPrice);
		_G.print("nPayType:" .. nPayType);
		_G.print("nOrderId:" .. nOrderId);
		
		_G.ThirdPlatformManager():getGiftComplete(_G.tostring(nUuid),_G.tostring(nGoodsID),_G.tostring(nPrice),_G.tostring(nPayType),_G.tostring(nOrderId));
   
	--完成充值下发道具时候，发送消息到Android用以统计 END
end

