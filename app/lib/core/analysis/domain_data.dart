// Knowledge base used by the rule engine: well-known legitimate domains,
// brands that scammers impersonate, multi-level public suffixes and free
// hosting services that are frequently abused for phishing pages.

/// Public suffixes made of two labels (subset of the Public Suffix List).
const Set<String> multiLevelSuffixes = {
  'co.uk', 'org.uk', 'ac.uk', 'gov.uk', 'me.uk', 'net.uk', //
  'com.au', 'net.au', 'org.au', 'edu.au', 'gov.au',
  'co.jp', 'ne.jp', 'or.jp', 'ac.jp', 'go.jp',
  'co.kr', 'or.kr', 'go.kr',
  'com.br', 'net.br', 'org.br', 'gov.br',
  'com.cn', 'net.cn', 'org.cn', 'gov.cn',
  'com.tr', 'gov.tr', 'edu.tr', 'org.tr',
  'com.sa', 'gov.sa', 'edu.sa', 'org.sa', 'net.sa',
  'com.eg', 'gov.eg', 'edu.eg', 'org.eg',
  'com.iq', 'gov.iq', 'edu.iq', 'org.iq', 'net.iq',
  'com.jo', 'gov.jo', 'edu.jo',
  'com.kw', 'gov.kw', 'edu.kw',
  'com.qa', 'gov.qa', 'edu.qa',
  'com.bh', 'gov.bh', 'com.om', 'gov.om',
  'gov.ae', 'co.ae', 'ac.ae', 'net.ae', 'org.ae',
  'com.lb', 'gov.lb', 'edu.lb', 'com.sy', 'gov.sy',
  'co.in', 'gov.in', 'ac.in', 'net.in', 'org.in',
  'com.pk', 'gov.pk', 'edu.pk',
  'co.id', 'go.id', 'ac.id',
  'com.my', 'gov.my', 'edu.my',
  'com.sg', 'gov.sg', 'edu.sg',
  'com.ph', 'gov.ph',
  'co.za', 'gov.za', 'ac.za', 'org.za',
  'com.ng', 'gov.ng', 'edu.ng',
  'com.mx', 'gob.mx', 'com.ar', 'gob.ar',
  'com.es', 'com.ua', 'com.ru', 'com.hk', 'com.tw', 'co.nz', 'co.il', 'org.il',
  // Free hosting / builders: every customer gets an own sub-domain, so the
  // customer part must be treated as the "registered" domain.
  'blogspot.com', 'github.io', 'web.app', 'firebaseapp.com', 'netlify.app',
  'vercel.app', 'pages.dev', 'workers.dev', 'herokuapp.com', 'wixsite.com',
  'weebly.com', 'godaddysites.com', '000webhostapp.com', 'glitch.me',
  'repl.co', 'replit.app', 'ngrok.io', 'ngrok-free.app', 'azurewebsites.net',
  'appspot.com', 'webflow.io', 'framer.app', 'carrd.co', 'square.site',
  'myshopify.com', 'wordpress.com', 'business.site', 'sites.google.com',
  'onrender.com', 'fly.dev', 'surge.sh', 'gitbook.io', 'notion.site',
  'blogger.com', 'tumblr.com', 'yolasite.com', 'jimdosite.com', 'strikingly.com',
  'ipfs.io', 'dweb.link', 'cloudflare-ipfs.com', 'r2.dev',
};

/// Hosting services where anybody can publish a page (often abused).
const Set<String> freeHostingSuffixes = {
  'blogspot.com', 'github.io', 'web.app', 'firebaseapp.com', 'netlify.app',
  'vercel.app', 'pages.dev', 'workers.dev', 'herokuapp.com', 'wixsite.com',
  'weebly.com', 'godaddysites.com', '000webhostapp.com', 'glitch.me',
  'repl.co', 'replit.app', 'ngrok.io', 'ngrok-free.app', 'azurewebsites.net',
  'appspot.com', 'webflow.io', 'framer.app', 'carrd.co', 'square.site',
  'myshopify.com', 'wordpress.com', 'business.site', 'onrender.com', 'fly.dev',
  'surge.sh', 'gitbook.io', 'notion.site', 'tumblr.com', 'yolasite.com',
  'jimdosite.com', 'strikingly.com', 'ipfs.io', 'dweb.link',
  'cloudflare-ipfs.com', 'r2.dev', 'sites.google.com',
};

/// Registered domains of large, well-known legitimate services.
const Set<String> trustedDomains = {
  'google.com', 'google.iq', 'google.co.uk', 'gmail.com', 'youtube.com', 'youtu.be',
  'goo.gl', 'g.co', 'android.com', 'googleusercontent.com', 'gstatic.com',
  'apple.com', 'icloud.com', 'apps.apple.com',
  'microsoft.com', 'live.com', 'outlook.com', 'office.com', 'office365.com',
  'microsoftonline.com', 'hotmail.com', 'bing.com', 'msn.com', 'skype.com',
  'xbox.com', 'azure.com', 'windows.com', 'linkedin.com',
  'facebook.com', 'fb.com', 'fb.me', 'messenger.com', 'instagram.com',
  'whatsapp.com', 'whatsapp.net', 'wa.me', 'meta.com', 'threads.net',
  'telegram.org', 't.me', 'telegram.me',
  'twitter.com', 'x.com', 't.co', 'tiktok.com', 'snapchat.com', 'pinterest.com',
  'reddit.com', 'quora.com', 'discord.com', 'discord.gg', 'viber.com',
  'amazon.com', 'amazon.co.uk', 'amazon.de', 'amazon.ae', 'amazon.sa',
  'amazon.eg', 'amazon.in', 'amzn.to', 'aws.amazon.com', 'ebay.com', 'aliexpress.com',
  'alibaba.com', 'noon.com', 'temu.com', 'shein.com',
  'paypal.com', 'paypal.me', 'visa.com', 'mastercard.com', 'americanexpress.com',
  'stripe.com', 'wise.com', 'westernunion.com', 'moneygram.com',
  'binance.com', 'coinbase.com', 'kraken.com', 'metamask.io',
  'netflix.com', 'spotify.com', 'shahid.mbc.net', 'mbc.net', 'osn.com',
  'github.com', 'gitlab.com', 'stackoverflow.com', 'wikipedia.org',
  'wikimedia.org', 'mozilla.org', 'cloudflare.com', 'dropbox.com',
  'zoom.us', 'adobe.com', 'yahoo.com', 'duckduckgo.com', 'openai.com',
  'anthropic.com', 'claude.ai', 'samsung.com', 'huawei.com', 'xiaomi.com',
  'dhl.com', 'fedex.com', 'ups.com', 'usps.com', 'aramex.com',
  'booking.com', 'airbnb.com', 'uber.com', 'careem.com', 'talabat.com',
  'bbc.com', 'bbc.co.uk', 'cnn.com', 'aljazeera.net', 'alarabiya.net',
  'skynewsarabia.com', 'reuters.com', 'nytimes.com',
  'coursera.org', 'udemy.com', 'edx.org', 'khanacademy.org',
  'steampowered.com', 'steamcommunity.com', 'epicgames.com', 'roblox.com',
  'playstation.com', 'nintendo.com', 'ea.com',
  // Official game top-up stores (PUBG Mobile UC, Free Fire diamonds)
  'midasbuy.com', 'pubg.com', 'pubgmobile.com', 'levelinfinite.com', 'garena.com',
  // Iraq
  'asiacell.com', 'zain.com', 'zaincash.iq', 'korektel.com', 'qi.iq',
  'earthlink.iq',
};

/// Suffixes whose sub-domains can only be registered by verified
/// institutions (government, universities).
const Set<String> institutionalSuffixes = {
  'gov.iq', 'edu.iq', 'gov', 'edu', 'mil', 'gov.uk', 'ac.uk', 'gov.sa',
  'edu.sa', 'gov.ae', 'ac.ae', 'gov.eg', 'edu.eg', 'gov.jo', 'edu.jo',
};

/// Brand keyword -> official registered domains.
const Map<String, List<String>> brandDomains = {
  'paypal': ['paypal.com', 'paypal.me'],
  'apple': ['apple.com', 'icloud.com'],
  'appleid': ['apple.com', 'icloud.com'],
  'icloud': ['icloud.com', 'apple.com'],
  'microsoft': ['microsoft.com', 'live.com', 'office.com', 'microsoftonline.com'],
  'outlook': ['outlook.com', 'live.com', 'microsoft.com', 'office.com'],
  'office365': ['office.com', 'microsoft.com', 'office365.com'],
  'hotmail': ['hotmail.com', 'live.com', 'outlook.com'],
  'google': ['google.com', 'google.iq', 'google.co.uk', 'gmail.com', 'youtube.com', 'goo.gl', 'g.co'],
  'gmail': ['gmail.com', 'google.com'],
  'youtube': ['youtube.com', 'youtu.be', 'google.com'],
  'facebook': ['facebook.com', 'fb.com', 'fb.me', 'meta.com', 'messenger.com'],
  'instagram': ['instagram.com', 'facebook.com', 'meta.com'],
  'whatsapp': ['whatsapp.com', 'whatsapp.net', 'wa.me', 'meta.com'],
  'telegram': ['telegram.org', 't.me', 'telegram.me'],
  'tiktok': ['tiktok.com'],
  'snapchat': ['snapchat.com'],
  'twitter': ['twitter.com', 'x.com', 't.co'],
  'linkedin': ['linkedin.com'],
  'netflix': ['netflix.com'],
  'spotify': ['spotify.com'],
  'amazon': ['amazon.com', 'amazon.co.uk', 'amazon.de', 'amazon.ae', 'amazon.sa', 'amazon.eg', 'amazon.in', 'amzn.to'],
  'ebay': ['ebay.com'],
  'aliexpress': ['aliexpress.com'],
  'binance': ['binance.com'],
  'coinbase': ['coinbase.com'],
  'metamask': ['metamask.io'],
  'blockchain': ['blockchain.com'],
  'trustwallet': ['trustwallet.com'],
  'dhl': ['dhl.com', 'dhl.de'],
  'fedex': ['fedex.com'],
  'usps': ['usps.com'],
  'aramex': ['aramex.com'],
  'mastercard': ['mastercard.com'],
  'visa': ['visa.com'],
  'westernunion': ['westernunion.com'],
  'steam': ['steampowered.com', 'steamcommunity.com'],
  'roblox': ['roblox.com'],
  'pubg': ['pubg.com', 'pubgmobile.com', 'midasbuy.com', 'levelinfinite.com'],
  'midasbuy': ['midasbuy.com'],
  'freefire': ['ff.garena.com', 'garena.com'],
  'samsung': ['samsung.com'],
  'dropbox': ['dropbox.com'],
  'docusign': ['docusign.com', 'docusign.net'],
  'adobe': ['adobe.com'],
  'yahoo': ['yahoo.com'],
  // Iraqi brands
  'asiacell': ['asiacell.com'],
  'zaincash': ['zaincash.iq', 'zain.com'],
  'zain': ['zain.com', 'zaincash.iq'],
  'korek': ['korektel.com'],
  'qicard': ['qi.iq'],
  'rafidain': [],
  'rasheed': [],
  'fastpay': [],
  'mastercardiq': [],
};

/// Popular domain labels used for typo-squatting detection (paypa1, g00gle...).
const List<String> typosquatTargets = [
  'paypal', 'google', 'facebook', 'instagram', 'whatsapp', 'telegram',
  'microsoft', 'outlook', 'apple', 'icloud', 'amazon', 'netflix', 'youtube',
  'twitter', 'linkedin', 'tiktok', 'snapchat', 'binance', 'coinbase',
  'metamask', 'gmail', 'yahoo', 'hotmail', 'asiacell', 'zaincash', 'korektel',
  'spotify', 'ebay', 'aliexpress', 'dropbox', 'steampowered', 'steamcommunity',
  'roblox', 'mastercard', 'westernunion', 'docusign', 'samsung',
];

/// Letters scammers swap to imitate brand names.
const Map<String, String> leetMap = {
  '0': 'o', '1': 'l', '3': 'e', '4': 'a', '5': 's', '7': 't', '8': 'b',
  '9': 'g', '@': 'a', '\$': 's',
};
