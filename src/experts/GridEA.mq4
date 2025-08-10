#property strict
#property copyright "MT4 Grid EA"
#property version   "1.00"

#include "../include/GridManager.mqh"
#include "../include/TechnicalAnalysis.mqh"
#include "../include/RiskManager.mqh"
#include "../include/APIClient.mqh"

input int MagicNumber = 12345;
input double GridStepPips = 20.0;
input int MaxPositions = 11;
input double LotsBase = 0.01;
input double MaxFloatLoss = 10.0;
input double MarginStop = 45.0;
input bool UseOpenRouterFilter = false;
input double OpenRouterThreshold = 0.75;
input bool UseEconomicFilter = true;
input string OpenRouterAPIKey = "";
input string EconomicAPIKey = "";

GridManager* gridManager;
TechnicalAnalysis* techAnalysis;
RiskManager* riskManager;
APIClient* apiClient;

int OnInit() {
    if(!IsTradeAllowed()) {
        Alert("自動売買が許可されていません");
        return INIT_FAILED;
    }
    
    if(Symbol() != "EURUSD") {
        Alert("このEAはEURUSD専用です");
        return INIT_FAILED;
    }
    
    gridManager = new GridManager(MagicNumber, GridStepPips, MaxPositions, LotsBase);
    techAnalysis = new TechnicalAnalysis();
    riskManager = new RiskManager(MaxFloatLoss, MarginStop);
    
    if(UseOpenRouterFilter || UseEconomicFilter) {
        apiClient = new APIClient(OpenRouterAPIKey, EconomicAPIKey);
    }
    
    Print("Grid EA 初期化完了");
    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason) {
    delete gridManager;
    delete techAnalysis;
    delete riskManager;
    if(apiClient != NULL) delete apiClient;
    
    Print("Grid EA 終了: ", reason);
}

void OnTick() {
    if(!IsTradeAllowed()) return;
    
    if(!riskManager.CheckRiskLimits()) {
        Print("リスク限界に達しました - 全ポジションを決済します");
        gridManager.CloseAllPositions();
        return;
    }
    
    int currentPositions = gridManager.CountPositions();
    
    if(currentPositions == 0) {
        if(CheckInitialEntry()) {
            OpenPosition(1);
        }
    }
    else if(currentPositions < MaxPositions) {
        if(gridManager.CheckGridDistance()) {
            OpenPosition(currentPositions + 1);
        }
    }
    
    if(currentPositions > 0) {
        gridManager.UpdateTakeProfits();
        
        double totalProfit = gridManager.GetTotalProfit();
        if(totalProfit > 0) {
            double tpTarget = currentPositions * 5.0 * MarketInfo(Symbol(), MODE_TICKVALUE) * LotsBase;
            if(totalProfit >= tpTarget) {
                Print("利益目標達成: ", totalProfit);
                gridManager.CloseAllPositions();
            }
        }
    }
}

bool CheckInitialEntry() {
    if(!techAnalysis.IsBelowEMA200()) {
        return false;
    }
    
    if(!techAnalysis.IsHighZone()) {
        return false;
    }
    
    if(!techAnalysis.HasReversalSignal()) {
        return false;
    }
    
    if(UseEconomicFilter && apiClient != NULL) {
        if(apiClient.HasUpcomingHighImpactEvent()) {
            Print("高インパクトイベントが予定されています - エントリーをスキップ");
            return false;
        }
    }
    
    if(UseOpenRouterFilter && apiClient != NULL) {
        double probability = 0;
        string action = apiClient.GetOpenRouterSignal(probability);
        
        if(action != "sell" || probability < OpenRouterThreshold) {
            Print("OpenRouterフィルター: ", action, " 確率: ", probability);
            return false;
        }
    }
    
    return true;
}

void OpenPosition(int positionNumber) {
    double lots = gridManager.GridLot(positionNumber);
    if(lots <= 0) {
        Print("無効なロットサイズ: ", lots);
        return;
    }
    
    double minLot = MarketInfo(Symbol(), MODE_MINLOT);
    double maxLot = MarketInfo(Symbol(), MODE_MAXLOT);
    lots = MathMax(minLot, MathMin(maxLot, lots));
    
    if(!riskManager.CheckMarginForOrder(lots)) {
        Print("証拠金不足: ", lots, " ロット");
        return;
    }
    
    int ticket = OrderSend(Symbol(), OP_SELL, lots, Bid, 3, 0, 0, 
                          "Grid EA #" + IntegerToString(positionNumber), 
                          MagicNumber, 0, clrRed);
    
    if(ticket < 0) {
        Print("オーダーエラー: ", GetLastError(), " ポジション: ", positionNumber);
    }
    else {
        Print("ポジション開設: #", ticket, " ロット: ", lots, " 価格: ", Bid);
    }
}