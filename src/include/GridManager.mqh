#property strict

#ifndef GRID_MANAGER_MQH
#define GRID_MANAGER_MQH

class GridManager {
private:
    int magicNumber;
    double gridStepPips;
    int maxPositions;
    double lotsBase;
    
public:
    GridManager(int magic, double stepPips, int maxPos, double baseLot) {
        magicNumber = magic;
        gridStepPips = stepPips;
        maxPositions = maxPos;
        lotsBase = baseLot;
    }
    
    double GridLot(int position) {
        if(position < 1 || position > maxPositions) return 0.0;
        
        double lots[11];
        lots[0] = NormalizeDouble(lotsBase * 2, 2);
        lots[1] = lots[0];
        lots[2] = NormalizeDouble(lotsBase * 3, 2);
        
        for(int i = 3; i < 11; i++) {
            lots[i] = NormalizeDouble(lots[i-1] * 1.5, 2);
        }
        
        return lots[position-1];
    }
    
    int CountPositions() {
        int count = 0;
        for(int i = 0; i < OrdersTotal(); i++) {
            if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) {
                if(OrderSymbol() == Symbol() && OrderMagicNumber() == magicNumber) {
                    count++;
                }
            }
        }
        return count;
    }
    
    bool CanOpenNewPosition() {
        return CountPositions() < maxPositions;
    }
    
    double GetLastPrice() {
        double lastPrice = 0;
        datetime lastTime = 0;
        
        for(int i = 0; i < OrdersTotal(); i++) {
            if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) {
                if(OrderSymbol() == Symbol() && OrderMagicNumber() == magicNumber) {
                    if(OrderOpenTime() > lastTime) {
                        lastTime = OrderOpenTime();
                        lastPrice = OrderOpenPrice();
                    }
                }
            }
        }
        
        return lastPrice;
    }
    
    bool CheckGridDistance() {
        double lastPrice = GetLastPrice();
        if(lastPrice == 0) return true;
        
        double currentPrice = Bid;
        double distance = MathAbs(currentPrice - lastPrice) / Point;
        
        return distance >= gridStepPips;
    }
    
    double CalculateDynamicTP() {
        int positions = CountPositions();
        double tpPips = positions * 5.0;
        return tpPips;
    }
    
    void CloseAllPositions() {
        for(int i = OrdersTotal() - 1; i >= 0; i--) {
            if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) {
                if(OrderSymbol() == Symbol() && OrderMagicNumber() == magicNumber) {
                    bool result = OrderClose(OrderTicket(), OrderLots(), 
                                           OrderType() == OP_BUY ? Bid : Ask, 
                                           3, clrRed);
                    if(!result) {
                        Print("Error closing order ", OrderTicket(), ": ", GetLastError());
                    }
                }
            }
        }
    }
    
    double GetTotalProfit() {
        double profit = 0;
        for(int i = 0; i < OrdersTotal(); i++) {
            if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) {
                if(OrderSymbol() == Symbol() && OrderMagicNumber() == magicNumber) {
                    profit += OrderProfit() + OrderSwap() + OrderCommission();
                }
            }
        }
        return profit;
    }
    
    void UpdateTakeProfits() {
        double tpPips = CalculateDynamicTP();
        double avgPrice = GetAveragePrice();
        
        if(avgPrice == 0) return;
        
        double tpPrice = avgPrice + tpPips * Point;
        
        for(int i = 0; i < OrdersTotal(); i++) {
            if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) {
                if(OrderSymbol() == Symbol() && OrderMagicNumber() == magicNumber) {
                    if(MathAbs(OrderTakeProfit() - tpPrice) > Point) {
                        bool result = OrderModify(OrderTicket(), OrderOpenPrice(), 
                                                OrderStopLoss(), tpPrice, 0, clrBlue);
                        if(!result) {
                            Print("Error modifying TP for order ", OrderTicket(), ": ", GetLastError());
                        }
                    }
                }
            }
        }
    }
    
private:
    double GetAveragePrice() {
        double totalLots = 0;
        double totalPrice = 0;
        
        for(int i = 0; i < OrdersTotal(); i++) {
            if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) {
                if(OrderSymbol() == Symbol() && OrderMagicNumber() == magicNumber) {
                    totalLots += OrderLots();
                    totalPrice += OrderOpenPrice() * OrderLots();
                }
            }
        }
        
        if(totalLots > 0) {
            return totalPrice / totalLots;
        }
        
        return 0;
    }
};

#endif