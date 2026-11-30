/*
	real time subtitle translate for PotPlayer using Bing (free) translator
	https://github.com/plainheart/bing-translate-api#bing-translator
	Free Bing Translator (bing.com/translator) - no API key required
*/

// void OnInitialize()
// void OnFinalize()
// string GetTitle() 														-> get title for UI
// string GetVersion														-> get version for manage
// string GetDesc()															-> get detail information
// string GetLoginTitle()													-> get title for login dialog
// string GetLoginDesc()													-> get desc for login dialog
// string GetUserText()														-> get user text for login dialog
// string GetPasswordText()													-> get password text for login dialog
// string ServerLogin(string User, string Pass)								-> login
// string ServerLogout()													-> logout
//------------------------------------------------------------------------------------------------
// array<string> GetSrcLangs() 												-> get source language
// array<string> GetDstLangs() 												-> get target language
// string Translate(string Text, string &in SrcLang, string &in DstLang) 	-> do translate !!

array<string> LangTable = 
{
	"ace",
	"af",
	"sq",
	"am",
	"ar",
	"arz",
	"ary",
	"arb",
	"hy",
	"as",
	"ast",
	"az",
	"ban",
	"bn",
	"ba",
	"eu",
	"bbc",
	"be",
	"bho",
	"bik",
	"brx",
	"bs",
	"bg",
	"yue",
	"ca",
	"ceb",
	"hne",
	"lzh",
	"zh-Hans",
	"zh-Hant",
	"co",
	"hr",
	"cs",
	"da",
	"prs",
	"dv",
	"doi",
	"nl",
	"en",
	"en-GB",
	"epo",
	"et",
	"fo",
	"fj",
	"fil",
	"fi",
	"fr",
	"fr-CA",
	"fy",
	"fur",
	"gl",
	"lug",
	"ka",
	"de",
	"el",
	"gu",
	"ht",
	"ha",
	"he",
	"hil",
	"hi",
	"mww",
	"hu",
	"iba",
	"is",
	"ig",
	"ilo",
	"id",
	"ikt",
	"iu",
	"iu-Latn",
	"ga",
	"it",
	"jam",
	"ja",
	"jav",
	"kea",
	"kn",
	"pam",
	"ks",
	"kk",
	"km",
	"rw",
	"tlh-Latn",
	"gom",
	"ko",
	"kri",
	"ku",
	"kmr",
	"ky",
	"lo",
	"la",
	"lv",
	"lij",
	"lim",
	"ln",
	"lt",
	"lmo",
	"dsb",
	"lb",
	"mk",
	"mai",
	"mg",
	"ms",
	"ml",
	"mt",
	"mr",
	"mwr",
	"mfe",
	"min",
	"mn-Cyrl",
	"mn-Mong",
	"my",
	"mi",
	"ne",
	"nb",
	"nno",
	"nya",
	"oc",
	"or",
	"pap",
	"ps",
	"fa",
	"pl",
	"pt",
	"pt-PT",
	"pa",
	"pnb",
	"otq",
	"ro",
	"run",
	"ru",
	"sm",
	"sa",
	"srd",
	"sr-Cyrl",
	"sr-Latn",
	"st",
	"nso",
	"tn",
	"crs",
	"sn",
	"scn",
	"sd",
	"si",
	"sk",
	"sl",
	"so",
	"es",
	"su",
	"sw",
	"sv",
	"ty",
	"tgk",
	"ta",
	"tt",
	"te",
	"tet",
	"th",
	"bo",
	"ti",
	"tpi",
	"to",
	"tr",
	"tk",
	"uk",
	"hsb",
	"ur",
	"ug",
	"uz",
	"vec",
	"vi",
	"war",
	"cy",
	"xh",
	"ydd",
	"yo",
	"yua",
	"zu"
};

string UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";

// Cached global config scraped from bing.com/translator
string g_IG = "";
string g_IID = "";
string g_Key = "";
string g_Token = "";

string ExtractBetween(string s, string start, string end)
{
	int i = s.findFirst(start);
	if (i < 0) return "";
	i = i + start.length();
	int j = s.findFirst(end, i);
	if (j < 0) return "";
	return s.substr(i, j - i);
}

bool FetchConfig()
{
	string html = HostUrlGetString("https://www.bing.com/translator", UserAgent);
	if (html.empty()) return false;

	string ig = ExtractBetween(html, "IG:\"", "\"");
	if (ig.empty()) ig = ExtractBetween(html, "IG\":\"", "\"");
	string iid = ExtractBetween(html, "data-iid=\"", "\"");

	// params_AbusePreventionHelper = [key, "token", interval]
	int p = html.findFirst("params_AbusePreventionHelper");
	string key = "";
	string token = "";
	if (p >= 0)
	{
		int lb = html.findFirst("[", p);
		int rb = html.findFirst("]", lb);
		if (lb >= 0 && rb > lb)
		{
			string arr = html.substr(lb + 1, rb - lb - 1);
			int c1 = arr.findFirst(",");
			if (c1 >= 0)
			{
				key = arr.substr(0, c1);
				int q1 = arr.findFirst("\"", c1);
				int q2 = arr.findFirst("\"", q1 + 1);
				if (q1 >= 0 && q2 > q1)
				{
					token = arr.substr(q1 + 1, q2 - q1 - 1);
				}
			}
		}
	}

	if (ig.empty() || token.empty()) return false;

	g_IG = ig;
	g_IID = iid;
	g_Key = key;
	g_Token = token;
	return true;
}

string GetTitle()
{
	return "{$CP949=Bing 번역 (무료)$}{$CP950=Bing 翻譯 (免費)$}{$CP0=Bing translate (free)$}";
}

string GetVersion()
{
	return "1";
}

string GetDesc()
{
	return "<a href=\"https://www.bing.com/translator\">https://www.bing.com/translator</a>";
}

string GetLoginTitle()
{
	return "Bing Translator (free)";
}

string GetLoginDesc()
{
	return "No API key required. Leave empty and click OK.";
}

string GetUserText()
{
	return "API key (optional):";
}

string GetPasswordText()
{
	return "";
}

string api_key;

string ServerLogin(string User, string Pass)
{
	api_key = User;
	return "200 ok";
}

void ServerLogout()
{
	api_key = "";
}

array<string> GetSrcLangs()
{
	array<string> ret = LangTable;

	ret.insertAt(0, ""); // empty is auto
	return ret;
}

array<string> GetDstLangs()
{
	array<string> ret = LangTable;

	return ret;
}

string ParseTranslation(string json)
{
	string ret = "";
	JsonReader Reader;
	JsonValue Root;

	if (Reader.parse(json, Root) && Root.isArray() && Root.size() > 0)
	{
		JsonValue item = Root[0];

		if (item.isObject())
		{
			JsonValue translations = item["translations"];

			if (translations.isArray() && translations.size() > 0)
			{
				JsonValue t = translations[0];

				if (t.isObject())
				{
					JsonValue text = t["text"];

					if (text.isString()) ret = text.asString();
				}
			}
		}
	}
	return ret;
}

string Translate(string Text, string &in SrcLang, string &in DstLang)
{
	string UNICODE_RLE = "\u202B";

	if (SrcLang.length() <= 0) SrcLang = "auto-detect";
	SrcLang.MakeLower();
	DstLang.MakeLower();

	if (SrcLang == "auto") SrcLang = "auto-detect";

	string fromLang = SrcLang;
	if (fromLang.empty()) fromLang = "auto-detect";

	// Ensure config
	if (g_IG.empty() || g_Token.empty())
	{
		if (!FetchConfig()) return "";
	}

	string url = "https://www.bing.com/ttranslatev3?isVertical=1&IG=" + g_IG + "&IID=" + g_IID;
	string header = "Content-Type: application/x-www-form-urlencoded\r\nReferer: https://www.bing.com/translator";
	string postData = "fromLang=" + HostUrlEncode(fromLang) + "&to=" + HostUrlEncode(DstLang) + "&text=" + HostUrlEncode(Text) + "&token=" + HostUrlEncode(g_Token) + "&key=" + g_Key;

	string resp = HostUrlGetString(url, UserAgent, header, postData);
	string ret = ParseTranslation(resp);

	// Retry once with refreshed config on failure
	if (ret.empty())
	{
		if (FetchConfig())
		{
			url = "https://www.bing.com/ttranslatev3?isVertical=1&IG=" + g_IG + "&IID=" + g_IID;
			postData = "fromLang=" + HostUrlEncode(fromLang) + "&to=" + HostUrlEncode(DstLang) + "&text=" + HostUrlEncode(Text) + "&token=" + HostUrlEncode(g_Token) + "&key=" + g_Key;
			resp = HostUrlGetString(url, UserAgent, header, postData);
			ret = ParseTranslation(resp);
		}
	}

	if (ret.length() > 0)
	{
		if (DstLang == "fa" || DstLang == "ar" || DstLang == "he") ret = UNICODE_RLE + ret;
		SrcLang = "UTF8";
		DstLang = "UTF8";
		return ret;
	}

	return "";
}

