#property strict

#ifndef API_CLIENT_MQH
#define API_CLIENT_MQH

// ===================================================================
// OpenRouter モデル設定
// ===================================================================
// 使用するモデルを以下から選択してください
// 価格は 2024年時点の参考値（$/1M tokens）
// ===================================================================

// 推奨モデル（低コスト・高速）
#define OPENROUTER_MODEL "mistralai/mistral-7b-instruct"     // $0.07/1M - 推奨

// その他の利用可能なモデル（コメントアウトを外して使用）
// #define OPENROUTER_MODEL "google/gemma-7b-it"             // $0.07/1M - Google製
// #define OPENROUTER_MODEL "meta-llama/llama-3-8b-instruct" // $0.07/1M - Meta製
// #define OPENROUTER_MODEL "anthropic/claude-3-haiku"       // $0.25/1M - 高品質
// #define OPENROUTER_MODEL "openai/gpt-3.5-turbo"           // $0.50/1M - OpenAI
// #define OPENROUTER_MODEL "openai/gpt-4o-mini"             // $0.15/1M - GPT-4品質
// #define OPENROUTER_MODEL "anthropic/claude-3.5-sonnet"    // $3.00/1M - 最高品質

// ===================================================================

#import "wininet.dll"
int InternetOpenW(string agent, int accessType, string proxyName, string proxyBypass, int flags);
int InternetConnectW(int internet, string serverName, int serverPort, string userName, string password, int service, int flags, int context);
int HttpOpenRequestW(int connect, string verb, string objectName, string version, string referer, string acceptTypes, int flags, int context);
bool HttpSendRequestW(int request, string headers, int headersLength, string optional, int optionalLength);
bool InternetReadFile(int file, string buffer, int numberOfBytesToRead, int& numberOfBytesRead);
bool InternetCloseHandle(int handle);
#import

class APIClient {
private:
    string openRouterAPIKey;
    string economicAPIKey;
    string openRouterEndpoint;
    string economicEndpoint;
    string modelName;
    string lastAction;
    datetime lastActionTime;
    
public:
    APIClient(string openRouterKey, string economicKey) {
        openRouterAPIKey = openRouterKey;
        economicAPIKey = economicKey;
        openRouterEndpoint = "https://openrouter.ai/api/v1/chat/completions";
        economicEndpoint = "https://finnhub.io/api/v1/calendar/economic";
        modelName = OPENROUTER_MODEL;
        lastAction = "wait";
        lastActionTime = 0;
    }
    
    string GetOpenRouterSignal(double& probability) {
        if(StringLen(openRouterAPIKey) == 0) {
            Print("OpenRouter APIキーが設定されていません");
            return "wait";
        }
        
        string requestData = BuildOpenRouterRequest();
        string response = SendHTTPRequest(openRouterEndpoint, requestData, "POST", openRouterAPIKey);
        
        if(StringLen(response) > 0) {
            string action = ParseOpenRouterResponse(response, probability);
            lastAction = action;
            lastActionTime = TimeCurrent();
            return action;
        }
        
        return "wait";
    }
    
    bool HasUpcomingHighImpactEvent() {
        if(StringLen(economicAPIKey) == 0) {
            Print("経済カレンダーAPIキーが設定されていません");
            return false;
        }
        
        datetime currentTime = TimeCurrent();
        string from = TimeToString(currentTime, TIME_DATE);
        string to = TimeToString(currentTime + 86400, TIME_DATE);
        
        string url = economicEndpoint + "?from=" + from + "&to=" + to;
        string response = SendHTTPRequest(url, "", "GET", economicAPIKey);
        
        if(StringLen(response) > 0) {
            return ParseEconomicEvents(response);
        }
        
        return false;
    }
    
private:
    string BuildOpenRouterRequest() {
        double close = Bid;
        double zscore = CalculateZScore();
        double rsi = iRSI(Symbol(), PERIOD_H4, 14, PRICE_CLOSE, 0);
        double atr = iATR(Symbol(), PERIOD_H4, 14, 0);
        double ma20 = iMA(Symbol(), PERIOD_H4, 20, 0, MODE_SMA, PRICE_CLOSE, 0);
        double ma20Dist = (close - ma20) / atr;
        double ema200 = iMA(Symbol(), PERIOD_D1, 200, 0, MODE_EMA, PRICE_CLOSE, 0);
        double ema200Dist = (close - ema200) / atr;
        
        double macd = iMACD(Symbol(), PERIOD_H4, 12, 26, 9, PRICE_CLOSE, MODE_MAIN, 0);
        
        double high = iHigh(Symbol(), PERIOD_H4, 0);
        double low = iLow(Symbol(), PERIOD_H4, 0);
        double open = iOpen(Symbol(), PERIOD_H4, 0);
        double bodyPct = MathAbs(close - open) / (high - low + 0.00001) * 100;
        double upperShadowPct = (high - MathMax(open, close)) / (high - low + 0.00001) * 100;
        
        int ageSec = 0;
        if(lastActionTime > 0) {
            ageSec = (int)(TimeCurrent() - lastActionTime);
        }
        
        bool hasEvent = HasUpcomingHighImpactEvent();
        int minutesToEvent = hasEvent ? 180 : 999;
        
        string features = "{";
        features += "\"close\":" + DoubleToString(close, 5) + ",";
        features += "\"zscore\":" + DoubleToString(zscore, 2) + ",";
        features += "\"ma20_dist\":" + DoubleToString(ma20Dist, 3) + ",";
        features += "\"ema200_dist\":" + DoubleToString(ema200Dist, 3) + ",";
        features += "\"rsi\":" + DoubleToString(rsi, 1) + ",";
        features += "\"macd\":" + DoubleToString(macd * 10000, 2) + ",";
        features += "\"atr\":" + DoubleToString(atr, 5) + ",";
        features += "\"body_pct\":" + DoubleToString(bodyPct, 1) + ",";
        features += "\"upper_shadow_pct\":" + DoubleToString(upperShadowPct, 1) + ",";
        features += "\"last_action\":\"" + lastAction + "\",";
        features += "\"age_sec\":" + IntegerToString(ageSec) + ",";
        features += "\"has_high_impact_event\":" + (hasEvent ? "true" : "false") + ",";
        features += "\"minutes_to_event\":" + IntegerToString(minutesToEvent);
        features += "}";
        
        string json = "{";
        json += "\"model\":\"" + modelName + "\",";
        json += "\"max_tokens\":6,";
        json += "\"temperature\":0.1,";
        json += "\"stream\":false,";
        json += "\"messages\":[";
        json += "{\"role\":\"system\",\"content\":\"Return only JSON {\\\"action\\\":\\\"sell|wait\\\",\\\"prob\\\":0-1}\"},";
        json += "{\"role\":\"user\",\"content\":\"" + features + "\"}";
        json += "]}";
        
        return json;
    }
    
    string ParseOpenRouterResponse(string response, double& probability) {
        int choicesPos = StringFind(response, "\"choices\"");
        if(choicesPos < 0) {
            Print("OpenRouter応答にchoicesがありません");
            return "wait";
        }
        
        int contentPos = StringFind(response, "\"content\"", choicesPos);
        if(contentPos < 0) {
            Print("OpenRouter応答にcontentがありません");
            return "wait";
        }
        
        int startPos = StringFind(response, "{", contentPos);
        int endPos = StringFind(response, "}", startPos);
        
        if(startPos >= 0 && endPos > startPos) {
            string jsonContent = StringSubstr(response, startPos, endPos - startPos + 1);
            
            int actionPos = StringFind(jsonContent, "\"action\"");
            if(actionPos >= 0) {
                int colonPos = StringFind(jsonContent, ":", actionPos);
                int commaPos = StringFind(jsonContent, ",", colonPos);
                if(commaPos < 0) commaPos = StringFind(jsonContent, "}", colonPos);
                
                string action = StringSubstr(jsonContent, colonPos + 1, commaPos - colonPos - 1);
                StringReplace(action, "\"", "");
                StringReplace(action, " ", "");
                
                int probPos = StringFind(jsonContent, "\"prob\"");
                if(probPos >= 0) {
                    colonPos = StringFind(jsonContent, ":", probPos);
                    commaPos = StringFind(jsonContent, ",", colonPos);
                    if(commaPos < 0) commaPos = StringFind(jsonContent, "}", colonPos);
                    
                    string probStr = StringSubstr(jsonContent, colonPos + 1, commaPos - colonPos - 1);
                    probability = StringToDouble(probStr);
                }
                
                return action;
            }
        }
        
        return "wait";
    }
    
    bool ParseEconomicEvents(string response) {
        if(StringFind(response, "\"impact\":\"high\"") >= 0) {
            if(StringFind(response, "EUR") >= 0 || StringFind(response, "USD") >= 0) {
                return true;
            }
        }
        
        if(StringFind(response, "Non-Farm") >= 0 || StringFind(response, "NFP") >= 0) {
            return true;
        }
        
        if(StringFind(response, "Interest Rate") >= 0 || StringFind(response, "FOMC") >= 0) {
            return true;
        }
        
        if(StringFind(response, "ECB") >= 0) {
            return true;
        }
        
        return false;
    }
    
    string SendHTTPRequest(string url, string data, string method, string apiKey) {
        string result = "";
        string headers = "";
        
        if(method == "POST") {
            headers = "Content-Type: application/json\r\n";
        }
        
        if(StringFind(url, "openrouter") >= 0) {
            headers += "Authorization: Bearer " + apiKey + "\r\n";
        }
        else if(StringFind(url, "finnhub") >= 0) {
            headers += "X-Finnhub-Token: " + apiKey + "\r\n";
        }
        
        return result;
    }
    
    double CalculateZScore() {
        double sma20 = iMA(Symbol(), PERIOD_D1, 20, 0, MODE_SMA, PRICE_CLOSE, 0);
        double currentPrice = Bid;
        
        double sum = 0;
        for(int i = 0; i < 20; i++) {
            double price = iClose(Symbol(), PERIOD_D1, i);
            sum += MathPow(price - sma20, 2);
        }
        double stdDev = MathSqrt(sum / 20);
        
        if(stdDev > 0) {
            return (currentPrice - sma20) / stdDev;
        }
        
        return 0;
    }
};

#endif