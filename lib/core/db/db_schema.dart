class DbSchema {
  static const dbName = 'fast_foodcrm.db';
  static const dbVersion = 4;

  static const tableUsers = 'users';
  static const tableSessions = 'sessions';
  static const tableCategories = 'categories';
  static const tableProducts = 'products';
  static const tableSales = 'sales';
  static const tableSaleItems = 'sale_items';
  static const tableTelegramQueue = 'telegram_queue';
  static const tableReceiptSettings = 'receipt_settings';
  static const tableTelegramSettings = 'telegram_settings';

  static const createUsers = '''
  CREATE TABLE $tableUsers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    pin_hash TEXT NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1,
    created_at INTEGER NOT NULL
  )
  ''';

  static const createSessions = '''
  CREATE TABLE $tableSessions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    started_at INTEGER NOT NULL,
    ended_at INTEGER,
    started_by_user_id INTEGER NOT NULL,
    ended_by_user_id INTEGER,
    total_amount INTEGER NOT NULL DEFAULT 0,
    FOREIGN KEY(started_by_user_id) REFERENCES $tableUsers(id),
    FOREIGN KEY(ended_by_user_id) REFERENCES $tableUsers(id)
  )
  ''';

  static const createCategories = '''
  CREATE TABLE $tableCategories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    color_hex TEXT NOT NULL,
    created_at INTEGER NOT NULL
  )
  ''';

  static const createProducts = '''
  CREATE TABLE $tableProducts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    price INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1,
    created_at INTEGER NOT NULL,
    sold_count INTEGER NOT NULL DEFAULT 0,
    FOREIGN KEY(category_id) REFERENCES $tableCategories(id)
  )
  ''';

  static const createSales = '''
  CREATE TABLE $tableSales (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    total_amount INTEGER NOT NULL,
    payment_type TEXT NOT NULL,
    delivery_type TEXT NOT NULL DEFAULT 'pickup',
    customer_phone TEXT,
    customer_address TEXT,
    status TEXT NOT NULL,
    refunded_at INTEGER,
    cancelled_at INTEGER,
    refunded_by_user_id INTEGER,
    FOREIGN KEY(session_id) REFERENCES $tableSessions(id),
    FOREIGN KEY(refunded_by_user_id) REFERENCES $tableUsers(id)
  )
  ''';

  static const createSaleItems = '''
  CREATE TABLE $tableSaleItems (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    sale_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    price INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    total_amount INTEGER NOT NULL,
    FOREIGN KEY(sale_id) REFERENCES $tableSales(id),
    FOREIGN KEY(product_id) REFERENCES $tableProducts(id)
  )
  ''';

  static const createTelegramQueue = '''
  CREATE TABLE $tableTelegramQueue (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL,
    payload TEXT NOT NULL,
    status TEXT NOT NULL,
    attempts INTEGER NOT NULL DEFAULT 0,
    created_at INTEGER NOT NULL,
    last_error TEXT,
    next_try_at INTEGER
  )
  ''';

  static const createReceiptSettings = '''
  CREATE TABLE $tableReceiptSettings (
    id INTEGER PRIMARY KEY,
    business_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    address TEXT NOT NULL,
    footer TEXT NOT NULL,
    logo_path TEXT,
    printer_name TEXT NOT NULL
  )
  ''';

  static const createTelegramSettings = '''
  CREATE TABLE $tableTelegramSettings (
    id INTEGER PRIMARY KEY,
    bot_token TEXT NOT NULL,
    chat_id TEXT NOT NULL
  )
  ''';
}
