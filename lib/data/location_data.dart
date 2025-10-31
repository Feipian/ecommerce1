// data/location_data.dart

class GlobalLocationData {
  // A static constant Map to hold the State -> City hierarchy.
  static const Map<String, List<String>> indianStateCityMap = {
    // Note: This is a highly truncated list for brevity.
    // You should fill this with the comprehensive list of cities for each state.
    'Andhra Pradesh': [
      'Visakhapatnam',
      'Vijayawada',
      'Guntur',
      'Nellore',
      'Kurnool',
    ],
    'Arunachal Pradesh': [
      'Itanagar',
      'Naharlagun',
      'Tawang',
    ],
    'Assam': [
      'Guwahati',
      'Silchar',
      'Dibrugarh',
    ],
    'Bihar': [
      'Patna',
      'Gaya',
      'Muzaffarpur',
    ],
    'Chhattisgarh': [
      'Raipur',
      'Bhilai',
      'Bilaspur',
    ],
    'Goa': [
      'Panaji',
      'Margao',
      'Vasco da Gama',
    ],
    'Gujarat': [
      'Ahmedabad',
      'Surat',
      'Vadodara',
      'Rajkot',
    ],
    'Haryana': [
      'Faridabad',
      'Gurugram',
      'Panipat',
    ],
    'Himachal Pradesh': [
      'Shimla',
      'Dharamshala',
      'Mandi',
    ],
    'Jharkhand': [
      'Ranchi',
      'Jamshedpur',
      'Dhanbad',
    ],
    'Karnataka': [
      'Bengaluru',
      'Mysuru',
      'Hubballi',
    ],
    'Kerala': [
      'Kochi',
      'Thiruvananthapuram',
      'Kozhikode',
    ],
    'Madhya Pradesh': [
      'Bhopal',
      'Indore',
      'Jabalpur',
    ],
    'Maharashtra': [
      'Mumbai',
      'Pune',
      'Nagpur',
      'Thane',
    ],
    // ... continue with the rest of the states and union territories.
    'Delhi': [
      'New Delhi',
      'Delhi',
    ],
    'Puducherry': [
      'Pondicherry',
      'Karaikal',
    ]
    // Add all remaining states and their cities here.
  };

  static const  Map<String, List<String>> TaiwanStateCityMap = {
    'Taipei City': [
      'Songshan District', 'Xinyi District', 'Daan District',
      'Zhongshan District', 'Zhongzheng District', 'Datong District',
      'Wanhua District', 'Wenshan District', 'Nangang District',
      'Neihu District', 'Shilin District', 'Beitou District',
    ],

    'New Taipei City': [
      'Banqiao District', 'Sanchong District', 'Zhonghe District',
      'Yonghe District', 'Xinzhuang District', 'Tucheng District',
      'Luzhou District', 'Shulin District', 'Xindian District',
      'Xizhi District', 'Tamsui District', 'Yingge District',
      'Sanxia District', 'Wugu District', 'Linkou District',
      'Taishan District', 'Bali District', 'Shenkeng District',
      'Shiding District', 'Pinglin District', 'Wulai District',
      'Gongliao District', 'Jinshan District', 'Wanli District',
      'Ruifang District', 'Pingxi District', 'Shuangxi District',
      'Sanzhi District', 'Shihmen District',
    ],

    'Taoyuan City': [
      'Taoyuan District', 'Zhongli District', 'Pingzhen District',
      'Bade District', 'Yangmei District', 'Daxi District',
      'Luzhu District', 'Guishan District', 'Dayuan District',
      'Longtan District', 'Xinwu District', 'Guanyin District',
      'Fuxing District',
    ],

    'Taichung City': [
      'Central District', 'East District', 'West District',
      'South District', 'North District', 'Xitun District',
      'Nantun District', 'Beitun District', 'Fengyuan District',
      'Dali District', 'Taiping District', 'Qingshui District',
      'Shalu District', 'Wuqi District', 'Dadu District',
      'Longjing District', 'Houli District', 'Tanzi District',
      'Daya District', 'Shengang District', 'Waipu District',
      'Dajia District', 'Daan District', 'Wuri District',
      'Wufeng District', 'Shigang District', 'Xinshe District',
      'Dongshi District', 'Heping District',
    ],

    'Tainan City': [
      'West Central District', 'East District', 'South District',
      'North District', 'Anping District', 'Annan District',
      'Yongkang District', 'Sinhua District', 'Gueiren District',
      'Xinying District', 'Madou District', 'Shanhua District',
      'Liuying District', 'Beimen District', 'Qigu District',
      'Jiali District', 'Yujing District', 'Zuozhen District',
      'Nanxi District', 'Nanhua District', 'Danei District',
      'Shanshang District', 'Xinshi District', 'Anding District',
      'Rende District', 'Guanmiao District', 'Longqi District',
      'Guantian District', 'Xigang District', 'Jiangjun District',
      'Xuejia District', 'Houbi District', 'Baihe District',
      'Dongshan District', 'Lioujia District', 'Xiaying District',
      'Yanshuei District',
    ],

    'Kaohsiung City': [
      'Xinxing District', 'Qianjin District', 'Lingya District',
      'Qianzhen District', 'Siaogang District', 'Yancheng District',
      'Gushan District', 'Zuoying District', 'Nanzih District',
      'Sanmin District', 'Cijin District', 'Fengshan District',
      'Daliao District', 'Linyuan District', 'Renwu District',
      'Dashe District', 'Gangshan District', 'Qiaotou District',
      'Niaosong District', 'Dashu District', 'Longqi District',
      'Tianliao District', 'Alian District', 'Mituo District',
      'Yongan District', 'Luzhu District', 'Hunei District',
      'Cieding District', 'Neimen District', 'Shanlin District',
      'Jiasian District', 'Liugui District', 'Meinong District',
      'Taoyuan District', 'Namasia District', 'Maolin District',
      'Yanchao District', 'Cishan District',
    ],
       // --- Counties (xiàn) ---

    'Yilan County': [
      'Yilan City', 'Luodong Township', 'Toucheng Township',
      'Jiaoxi Township', 'Zhuangwei Township', 'Yuanshan Township',
      'Wujie Township', 'Dongshan Township', 'Su-ao Township',
      'Datong Township', 'Nan-ao Township', 'Sanshing Township',
    ],

    'Hsinchu County': [
      'Zhubei City', 'Zhudong Township', 'Xinpu Township',
      'Guanxi Township', 'Hukou Township', 'Xinfeng Township',
      'Qionglin Township', 'Baoshan Township', 'Hengshan Township',
      'Beipu Township', 'Emei Township', 'Jianshi Township',
      'Wufeng Township',
    ],

    'Miaoli County': [
      'Miaoli City', 'Toufen City', 'Yuanli Township',
      'Zhuolan Township', 'Tongxiao Township', 'Houlong Township',
      'Zunan Township', 'Sihu Township', 'Tongsiao Township',
      'Sanwan Township', 'Dahu Township', 'Gongguan Township',
      'Xihu Township', 'Zaociao Township', 'Touwu Township',
      'Tongluo Township', 'Sanyi Township', 'Shihtan Township',
    ],

    'Changhua County': [
      'Changhua City', 'Yuanlin City', 'Lukang Township',
      'Hemei Township', 'Beidou Township', 'Dounan Township',
      'Tianzhong Township', 'Pitou Township', 'Erlin Township',
      'Xihu Township', 'Huatan Township', 'Fenyuan Township',
      'Xiushui Township', 'Shengang Township', 'Xianxi Township',
      'Fuxing Township', 'Puxin Township', 'Dacun Township',
      'Shetou Township', 'Tianwei Township', 'Ershui Township',
      'Xizhou Township', 'Dacheng Township', 'Fangyuan Township',
    ],

    'Nantou County': [
      'Nantou City', 'Puli Township', 'Caotun Township',
      'Zhushan Township', 'Jiji Township', 'Mingjian Township',
      'Lugu Township', 'Zhongliao Township', 'Yuchi Township',
      'Guoxing Township', 'Shueili Township', 'Xinyi Township',
      'Ren-ai Township',
    ],

    'Yunlin County': [
      'Douliu City', 'Beigang Township', 'Dounan Township',
      'Huwei Township', 'Dapi Township', 'Tuku Township',
      'Mailiao Township', 'Erlun Township', 'Lunbei Township',
      'Baozhong Township', 'Taixi Township', 'Dongshi Township',
      'Sihu Township', 'Kouhu Township', 'Yuanchang Township',
      'Xiluo Township', 'Gukeng Township', 'Linnei Township',
      'Cihtong Township', 'Dounan Township',
    ],

    'Chiayi County': [
      'Taibao City', 'Puzi City', 'Budai Township',
      'Dalin Township', 'Meishan Township', 'Zhuqi Township',
      'Shuishang Township', 'Minxiong Township', 'Xikou Township',
      'Xingang Township', 'Liujiao Township', 'Dongshi Township',
      'Lucao Township', 'Zhongpu Township', 'Fanlu Township',
      'Dapu Township', 'Yizhu Township', 'Alishan Township',
    ],

    'Pingtung County': [
      'Pingtung City', 'Chaozhou Township', 'Donggang Township',
      'Hengchun Township', 'Wandan Township', 'Changzhi Township',
      'Linluo Township', 'Jiuru Township', 'Ligang Township',
      'Yanpu Township', 'Gaoshu Township', 'Wanluan Township',
      'Neipu Township', 'Jiadong Township', 'Xinpi Township',
      'Nanzhou Township', 'Linbian Township', 'Kanding Township',
      'Checheng Township', 'Manzhou Township', 'Fangliao Township',
      'Fangshan Township', 'Sandimen Township', 'Wutai Township',
      'Majia Township', 'Laiyi Township', 'Shizi Township',
      'Mudan Township', 'Liuqiu Township', 'Jinhai Township',
    ],

    'Taitung County': [
      'Taitung City', 'Chenggong Township', 'Guanshan Township',
      'Beinan Township', 'Luye Township', 'Chishang Township',
      'Donghe Township', 'Taimali Township', 'Dawu Township',
      'Jinfeng Township', 'Changbin Township', 'Haiduan Township',
      'Yanping Township', 'Lanyu Township', 'Ludao Township',
    ],

    'Hualien County': [
      'Hualien City', 'Ji-an Township', 'Xincheng Township',
      'Shoufeng Township', 'Fenglin Township', 'Guangfu Township',
      'Ruisui Township', 'Fengbin Township', 'Yuli Township',
      'Fuli Township', 'Xiulin Township', 'Wanrong Township',
      'Zhuoxi Township',
    ],

    'Penghu County': [
      'Magong City', 'Huxi Township', 'Baisha Township',
      'Xiyu Township', 'Wangan Township', 'Cimei Township',
    ],

    'Kinmen County': [
      'Jincheng Township', 'Jinsha Township', 'Jinning Township',
      'Jinhu Township', 'Lieyu Township', 'Wuqiu Township',
    ],

    'Lienchiang County': [
      'Nangan Township', 'Beigan Township', 'Juguang Township',
      'Dongyin Township',
    ],
    };

  // ✅ Helper list for easy access to state names (Dropdown list)
  static final List<String> indianStates = indianStateCityMap.keys.toList();
  static const Map<String, Map<String, List<String>>> countryStateMap = {
    'India': indianStateCityMap,
    'Taiwan': TaiwanStateCityMap,
    // Add more countries here!
    // 'United States': usStateCityMap,
  };

  // New List: All available countries
  static final List<String> availableCountries = countryStateMap.keys.toList();

  // New Helper: Get states for a country
  static Map<String, List<String>> getStatesForCountry(String country) {
    return countryStateMap[country] ?? {};
  }

}