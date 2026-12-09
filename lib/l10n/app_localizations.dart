enum AppLanguage { en, ru, kz }

class AppLocalizations {
  final AppLanguage language;

  AppLocalizations(this.language);

  static final Map<String, Map<AppLanguage, String>> _localizedValues = {
    // App Branding
    'app_name': {
      AppLanguage.ru: 'GreenLand',
      AppLanguage.kz: 'GreenLand',
      AppLanguage.en: 'GreenLand',
    },
    'app_tagline': {
      AppLanguage.ru: 'Экосистема умной теплицы',
      AppLanguage.kz: 'Ақылды жылыжай экожүйесі',
      AppLanguage.en: 'Smart Greenhouse Ecosystem',
    },

    // Navigation
    'nav_dashboard': {
      AppLanguage.ru: 'Дашборд',
      AppLanguage.kz: 'Бақылау',
      AppLanguage.en: 'Dashboard',
    },
    'nav_control': {
      AppLanguage.ru: 'Управление',
      AppLanguage.kz: 'Басқару',
      AppLanguage.en: 'Controls',
    },
    'nav_analytics': {
      AppLanguage.ru: 'Аналитика',
      AppLanguage.kz: 'Талдау',
      AppLanguage.en: 'Analytics',
    },
    'nav_settings': {
      AppLanguage.ru: 'Настройки',
      AppLanguage.kz: 'Баптаулар',
      AppLanguage.en: 'Settings',
    },

    // Auth Screen (M1)
    'login_title': {
      AppLanguage.ru: 'Вход в GreenLand',
      AppLanguage.kz: 'GreenLand жүйесіне кіру',
      AppLanguage.en: 'Sign In to GreenLand',
    },
    'login_subtitle': {
      AppLanguage.ru: 'Управление микроклиматом и энергосбережением',
      AppLanguage.kz: 'Микроклимат пен энергияны үнемдеуді басқару',
      AppLanguage.en: 'Greenhouse climate and energy management',
    },
    'email_label': {
      AppLanguage.ru: 'Email / Логин',
      AppLanguage.kz: 'Email / Логин',
      AppLanguage.en: 'Email',
    },
    'password_label': {
      AppLanguage.ru: 'Пароль',
      AppLanguage.kz: 'Құпиясөз',
      AppLanguage.en: 'Password',
    },
    'login_btn': {
      AppLanguage.ru: 'Войти в теплицу',
      AppLanguage.kz: 'Жылыжайға кіру',
      AppLanguage.en: 'Sign in',
    },
    'quick_demo_login': {
      AppLanguage.ru: 'Демо-вход (Фермер Ерлан)',
      AppLanguage.kz: 'Демо-кіру (Ерлан фермер)',
      AppLanguage.en: 'Try demo as Erlan',
    },
    'auth_header_subtitle': {
      AppLanguage.ru: 'Мониторинг и управление теплицей',
      AppLanguage.kz: 'Жылыжайды бақылау және басқару',
      AppLanguage.en: 'Greenhouse monitoring and control',
    },
    'auth_welcome_back': {
      AppLanguage.ru: 'С возвращением',
      AppLanguage.kz: 'Қош келдіңіз',
      AppLanguage.en: 'Welcome back',
    },
    'auth_create_account': {
      AppLanguage.ru: 'Создать аккаунт',
      AppLanguage.kz: 'Тіркелгі жасау',
      AppLanguage.en: 'Create your account',
    },
    'auth_check_email': {
      AppLanguage.ru: 'Проверьте почту',
      AppLanguage.kz: 'Поштаны тексеріңіз',
      AppLanguage.en: 'Check your email',
    },
    'auth_signin_desc': {
      AppLanguage.ru: 'Войдите для управления теплицей.',
      AppLanguage.kz: 'Жылыжайды басқару үшін кіріңіз.',
      AppLanguage.en: 'Sign in to manage your greenhouse.',
    },
    'auth_signup_desc': {
      AppLanguage.ru: 'Создайте аккаунт с помощью email.',
      AppLanguage.kz: 'Email арқылы тіркелгі жасаңыз.',
      AppLanguage.en: 'Create an account with your email.',
    },
    'auth_verify_desc': {
      AppLanguage.ru:
          'Откройте ссылку подтверждения в письме и вернитесь для входа.',
      AppLanguage.kz:
          'Хаттағы растау сілтемесін ашып, кіру үшін қайта оралыңыз.',
      AppLanguage.en:
          'Open the confirmation link in your email, then return here to sign in.',
    },
    'auth_confirm_password': {
      AppLanguage.ru: 'Подтвердите пароль',
      AppLanguage.kz: 'Құпиясөзді растаңыз',
      AppLanguage.en: 'Confirm password',
    },
    'auth_signup_btn': {
      AppLanguage.ru: 'Зарегистрироваться',
      AppLanguage.kz: 'Тіркелу',
      AppLanguage.en: 'Sign up',
    },
    'auth_signin_btn': {
      AppLanguage.ru: 'Войти',
      AppLanguage.kz: 'Кіру',
      AppLanguage.en: 'Sign in',
    },
    'auth_back_to_signin': {
      AppLanguage.ru: 'Вернуться ко входу',
      AppLanguage.kz: 'Кіруге оралу',
      AppLanguage.en: 'Back to sign in',
    },
    'auth_please_wait': {
      AppLanguage.ru: 'Подождите…',
      AppLanguage.kz: 'Күте тұрыңыз…',
      AppLanguage.en: 'Please wait…',
    },
    'auth_switch_to_signup': {
      AppLanguage.ru: 'Впервые в GreenLand? Регистрация',
      AppLanguage.kz: 'GreenLand-та алғаш рет пе? Тіркелу',
      AppLanguage.en: 'New to GreenLand? Sign up',
    },
    'auth_switch_to_signin': {
      AppLanguage.ru: 'Уже есть аккаунт? Войти',
      AppLanguage.kz: 'Тіркелгіңіз бар ма? Кіру',
      AppLanguage.en: 'Already have an account? Sign in',
    },
    'auth_invalid_email': {
      AppLanguage.ru: 'Введите корректный email.',
      AppLanguage.kz: 'Дұрыс email енгізіңіз.',
      AppLanguage.en: 'Enter a valid email address.',
    },
    'auth_short_password': {
      AppLanguage.ru: 'Введите не менее 6 символов.',
      AppLanguage.kz: 'Кемінде 6 таңба енгізіңіз.',
      AppLanguage.en: 'Enter at least 6 characters.',
    },
    'auth_passwords_mismatch': {
      AppLanguage.ru: 'Пароли не совпадают.',
      AppLanguage.kz: 'Құпиясөздер сәйкес келмейді.',
      AppLanguage.en: 'Passwords do not match.',
    },
    'auth_offline_mode_note': {
      AppLanguage.ru: 'Автономный режим: вход без облака Supabase',
      AppLanguage.kz: 'Дербес режим: Supabase бұлтынсыз кіру',
      AppLanguage.en: 'Offline mode: local authentication active',
    },

    // Dashboard Screen (M2)
    'greenhouse_title': {
      AppLanguage.ru: 'Теплица №1 (Томаты)',
      AppLanguage.kz: '№1 Жылыжай (Қызанақ)',
      AppLanguage.en: 'Greenhouse 1 · Tomatoes',
    },
    'status_all_good': {
      AppLanguage.ru: 'Все параметры в норме',
      AppLanguage.kz: 'Барлық көрсеткіштер қалыпты',
      AppLanguage.en: 'All readings in range',
    },
    'status_warning': {
      AppLanguage.ru: 'Внимание: отклонение нормы',
      AppLanguage.kz: 'Назар аударыңыз: ауытқу бар',
      AppLanguage.en: 'Warning: Parameter Deviation',
    },
    'status_danger': {
      AppLanguage.ru: 'Тревога: критический уровень',
      AppLanguage.kz: 'Дабыл: қауіпті деңгей',
      AppLanguage.en: 'Critical: Threshold Breached',
    },
    'last_update': {
      AppLanguage.ru: 'Обновлено',
      AppLanguage.kz: 'Жаңартылды',
      AppLanguage.en: 'Updated',
    },
    'param_air_temp': {
      AppLanguage.ru: 'Температура воздуха',
      AppLanguage.kz: 'Ауа температурасы',
      AppLanguage.en: 'Air temperature',
    },
    'param_air_humidity': {
      AppLanguage.ru: 'Влажность воздуха',
      AppLanguage.kz: 'Ауа ылғалдылығы',
      AppLanguage.en: 'Air humidity',
    },
    'param_soil_moisture': {
      AppLanguage.ru: 'Влажность почвы',
      AppLanguage.kz: 'Топырақ ылғалдылығы',
      AppLanguage.en: 'Soil moisture',
    },
    'param_light_level': {
      AppLanguage.ru: 'Освещенность',
      AppLanguage.kz: 'Жарық деңгейі',
      AppLanguage.en: 'Light level',
    },

    // Status Chips (M2)
    'chip_normal': {
      AppLanguage.ru: 'Норма',
      AppLanguage.kz: 'Қалыпты',
      AppLanguage.en: 'Normal',
    },
    'chip_warning': {
      AppLanguage.ru: 'Внимание',
      AppLanguage.kz: 'Абайлаңыз',
      AppLanguage.en: 'Warning',
    },
    'chip_overheat': {
      AppLanguage.ru: 'Перегрев',
      AppLanguage.kz: 'Қызып кетті',
      AppLanguage.en: 'Overheating',
    },
    'chip_drought': {
      AppLanguage.ru: 'Засуха',
      AppLanguage.kz: 'Құрғақшылық',
      AppLanguage.en: 'Drought',
    },
    'chip_dry': {
      AppLanguage.ru: 'Сухо',
      AppLanguage.kz: 'Құрғақ',
      AppLanguage.en: 'Dry',
    },
    'chip_optimum': {
      AppLanguage.ru: 'Оптимум',
      AppLanguage.kz: 'Оңтайлы',
      AppLanguage.en: 'Optimum',
    },

    // Remote Control Screen (M3)
    'control_title': {
      AppLanguage.ru: 'Управление оборудованием',
      AppLanguage.kz: 'Құрылғыларды басқару',
      AppLanguage.en: 'Equipment controls',
    },
    'actuator_irrigation': {
      AppLanguage.ru: 'Капельный полив',
      AppLanguage.kz: 'Тамшылатып суару',
      AppLanguage.en: 'Drip irrigation',
    },
    'actuator_irrigation_desc': {
      AppLanguage.ru: 'Включение насоса орошения грядок',
      AppLanguage.kz: 'Жүйектерді суару сорғысын қосу',
      AppLanguage.en: 'Water pump for plant beds',
    },
    'actuator_ventilation': {
      AppLanguage.ru: 'Вентиляция (Фрамуги)',
      AppLanguage.kz: 'Желдету (Желкөздер)',
      AppLanguage.en: 'Ventilation',
    },
    'actuator_ventilation_desc': {
      AppLanguage.ru: 'Сервопривод окон для охлаждения',
      AppLanguage.kz: 'Салқындатуға арналған терезе жетегі',
      AppLanguage.en: 'Opens vents to cool the greenhouse',
    },
    'actuator_heater': {
      AppLanguage.ru: 'Отопление (Тепловентилятор)',
      AppLanguage.kz: 'Жылыту (Жылу желдеткіші)',
      AppLanguage.en: 'Heating',
    },
    'actuator_heater_desc': {
      AppLanguage.ru: 'Поддержание ночной температуры',
      AppLanguage.kz: 'Түнгі температураны ұстап тұру',
      AppLanguage.en: 'Greenhouse heater',
    },
    'actuator_lighting': {
      AppLanguage.ru: 'Фитоосвещение',
      AppLanguage.kz: 'Фитожарықтандыру',
      AppLanguage.en: 'Grow lights',
    },
    'actuator_lighting_desc': {
      AppLanguage.ru: 'Досвечивание в ночной льготный тариф',
      AppLanguage.kz: 'Түнгі жеңілдікті тарифте қосымша жарық',
      AppLanguage.en: 'Supplemental lighting for crops',
    },
    'state_active': {
      AppLanguage.ru: 'АКТИВНО',
      AppLanguage.kz: 'ҚОСУЛЫ',
      AppLanguage.en: 'On',
    },
    'state_inactive': {
      AppLanguage.ru: 'ВЫКЛЮЧЕНО',
      AppLanguage.kz: 'ӨШІРУЛІ',
      AppLanguage.en: 'Off',
    },
    'latency_indicator': {
      AppLanguage.en: 'Response time',
      AppLanguage.ru: 'Время отклика',
      AppLanguage.kz: 'Жауап беру уақыты',
    },
    'btn_turn_all_off': {
      AppLanguage.ru: 'Выключить все приборы',
      AppLanguage.kz: 'Барлық құрылғыларды өшіру',
      AppLanguage.en: 'Turn off all devices',
    },

    // Operating Modes (M4)
    'mode_auto': {
      AppLanguage.ru: 'Автоматический режим',
      AppLanguage.kz: 'Автоматты режим',
      AppLanguage.en: 'Automatic mode',
    },
    'mode_manual': {
      AppLanguage.ru: 'Ручной режим',
      AppLanguage.kz: 'Қолмен басқару',
      AppLanguage.en: 'Manual mode',
    },
    'auto_rule_active': {
      AppLanguage.ru: 'Автоматика активна: полив при почве < 30%',
      AppLanguage.kz: 'Автоматика қосулы: топырақ < 30% болса суарады',
      AppLanguage.en: 'Irrigation and ventilation rules are active',
    },

    // Alerts (M5)
    'alert_overheat_title': {
      AppLanguage.ru: 'Предупреждение: Перегрев!',
      AppLanguage.kz: 'Ескерту: Қатты қызып кетті!',
      AppLanguage.en: 'Warning: Overheating!',
    },
    'alert_overheat_body': {
      AppLanguage.ru:
          'Температура 32.5°C превысила порог. Рекомендуется открыть вентиляцию.',
      AppLanguage.kz:
          'Температура 32.5°C шектен асты. Желдетуді ашу ұсынылады.',
      AppLanguage.en:
          'Temperature 32.5°C exceeded limit. Open ventilation to cool down.',
    },

    // Analytics & History (M6)
    'analytics_title': {
      AppLanguage.ru: 'История и Графики (7 дней)',
      AppLanguage.kz: 'Тарих және Графиктер (7 күн)',
      AppLanguage.en: 'History and charts',
    },
    'period_24h': {
      AppLanguage.ru: '24 часа',
      AppLanguage.kz: '24 сағат',
      AppLanguage.en: '24 hours',
    },
    'period_7d': {
      AppLanguage.ru: '7 дней',
      AppLanguage.kz: '7 күн',
      AppLanguage.en: '7 days',
    },
    'chart_soil_title': {
      AppLanguage.ru: 'Динамика влажности почвы (%)',
      AppLanguage.kz: 'Топырақ ылғалдылығының динамикасы (%)',
      AppLanguage.en: 'Soil moisture, %',
    },
    'chart_temp_title': {
      AppLanguage.ru: 'Температура воздуха (°C)',
      AppLanguage.kz: 'Ауа температурасы (°C)',
      AppLanguage.en: 'Air temperature, °C',
    },
    'water_deficit_event': {
      AppLanguage.ru: 'Обнаружен дефицит влаги: Вт, 14:00 (22%)',
      AppLanguage.kz: 'Ылғал тапшылығы анықталды: Сейсенбі, 14:00 (22%)',
      AppLanguage.en: 'Moisture deficit identified: Tue, 14:00 (22%)',
    },

    // Settings & Signature Feature (M7 & Energy Optimizer)
    'settings_title': {
      AppLanguage.ru: 'Настройки и Тарифы',
      AppLanguage.kz: 'Баптаулар мен Тарифтер',
      AppLanguage.en: 'Settings and tariffs',
    },
    'signature_feature_title': {
      AppLanguage.ru: 'Оптимизатор затрат энергии (тенге)',
      AppLanguage.kz: 'Энергия шығынын оңтайландыру (теңге)',
      AppLanguage.en: 'Energy Cost Optimizer (Tenge)',
    },
    'energy_saved_month': {
      AppLanguage.ru: 'Экономия в этом месяце:',
      AppLanguage.kz: 'Осы айдағы үнемдеу:',
      AppLanguage.en: 'Saved this month:',
    },
    'night_tariff_badge': {
      AppLanguage.ru: 'Ночной тариф: 11.20 ₸/кВт⋅ч (скидка 60%)',
      AppLanguage.kz: 'Түнгі тариф: 11.20 ₸/кВт⋅сағ (60% жеңілдік)',
      AppLanguage.en: 'Off-peak tariff: 11.20 ₸/kWh (60% off)',
    },
    'day_tariff_badge': {
      AppLanguage.ru: 'Дневной тариф: 28.50 ₸/кВт⋅ч',
      AppLanguage.kz: 'Күндізгі тариф: 28.50 ₸/кВт⋅сағ',
      AppLanguage.en: 'Peak daytime tariff: 28.50 ₸/kWh',
    },
    'thresholds_header': {
      AppLanguage.ru: 'Пороговые значения автоматики',
      AppLanguage.kz: 'Автоматиканың шекті мәндері',
      AppLanguage.en: 'Automation thresholds',
    },
    'min_soil_threshold': {
      AppLanguage.ru: 'Мин. влажность почвы (старт полива)',
      AppLanguage.kz: 'Мин. топырақ ылғалдылығы (суаруды бастау)',
      AppLanguage.en: 'Min. soil moisture',
    },
    'max_temp_threshold': {
      AppLanguage.ru: 'Макс. температура (старт вентиляции)',
      AppLanguage.kz: 'Макс. температура (желдетуді бастау)',
      AppLanguage.en: 'Max. temperature',
    },
    'lang_selector_title': {
      AppLanguage.ru: 'Тіл / Язык / Language',
      AppLanguage.kz: 'Тіл / Язык / Language',
      AppLanguage.en: 'Interface language',
    },
    'btn_logout': {
      AppLanguage.ru: 'Выйти из системы',
      AppLanguage.kz: 'Жүйеден шығу',
      AppLanguage.en: 'Sign out',
    },

    // Failure Handling (M8)
    'offline_banner_title': {
      AppLanguage.ru: 'Нет связи с теплицей',
      AppLanguage.kz: 'Жылыжаймен байланыс жоқ',
      AppLanguage.en: 'Connection lost',
    },
    'offline_banner_desc': {
      AppLanguage.ru:
          'Симулятор отключен. Показаны кэшированные данные. Приложение работает стабильно.',
      AppLanguage.kz:
          'Симулятор өшірулі. Соңғы сақталған деректер көрсетілген. Қосымша тұрақты жұмыс істеп тұр.',
      AppLanguage.en: 'Showing the last saved readings.',
    },
    'btn_retry': {
      AppLanguage.ru: 'Повторить подключение',
      AppLanguage.kz: 'Қайта қосылу',
      AppLanguage.en: 'Retry Connection',
    },
    'test_offline_mode': {
      AppLanguage.ru: 'Симуляция обрыва связи (Стресс-тест M8)',
      AppLanguage.kz: 'Байланыс үзілуін тексеру (M8 стресс-тест)',
      AppLanguage.en: 'Simulate connection loss',
    },
    'scenario2_overheat': {
      AppLanguage.ru: 'Сценарий 2: Перегрев',
      AppLanguage.kz: '2-сценарий: Қызып кету',
      AppLanguage.en: 'Simulate overheating',
    },
    'restore_connection': {
      AppLanguage.ru: 'Восстановить связь',
      AppLanguage.kz: 'Байланысты қалпына келтіру',
      AppLanguage.en: 'Restore connection',
    },
    'stress_test_action': {
      AppLanguage.ru: 'Стресс-тест M8 (Офлайн)',
      AppLanguage.kz: 'M8 стресс-тест (Офлайн)',
      AppLanguage.en: 'M8 Stress-Test (Offline)',
    },
    'open_controls': {
      AppLanguage.en: 'Open ventilation controls',
      AppLanguage.ru: 'Открыть управление вентиляцией',
      AppLanguage.kz: 'Желдетуді басқаруды ашу',
    },
    'equipment_online': {
      AppLanguage.en: 'Equipment online',
      AppLanguage.ru: 'Оборудование на связи',
      AppLanguage.kz: 'Жабдық байланыста',
    },
    'monthly_energy_savings': {
      AppLanguage.en: 'Monthly energy savings',
      AppLanguage.ru: 'Экономия за месяц',
      AppLanguage.kz: 'Айлық энергия үнемі',
    },
    'day_short': {
      AppLanguage.en: 'Day',
      AppLanguage.ru: 'День',
      AppLanguage.kz: 'Күндіз',
    },
    'night_short': {
      AppLanguage.en: 'Night',
      AppLanguage.ru: 'Ночь',
      AppLanguage.kz: 'Түнде',
    },
    'connection_offline': {
      AppLanguage.en: 'Offline',
      AppLanguage.ru: 'Нет связи',
      AppLanguage.kz: 'Байланыс жоқ'
    },
    'connection_online': {
      AppLanguage.en: 'Online',
      AppLanguage.ru: 'На связи',
      AppLanguage.kz: 'Байланыста'
    },
    'notifications': {
      AppLanguage.en: 'Notifications',
      AppLanguage.ru: 'Уведомления',
      AppLanguage.kz: 'Хабарландырулар'
    },
    'no_notifications': {
      AppLanguage.en: 'No active alerts',
      AppLanguage.ru: 'Нет активных предупреждений',
      AppLanguage.kz: 'Белсенді ескертулер жоқ'
    },
    'command_confirmed': {
      AppLanguage.en: 'Device state confirmed',
      AppLanguage.ru: 'Состояние устройства подтверждено',
      AppLanguage.kz: 'Құрылғы күйі расталды'
    },
    'command_unconfirmed': {
      AppLanguage.en:
          'Could not confirm the command. Check the device state before retrying.',
      AppLanguage.ru:
          'Команда не подтверждена. Проверьте состояние устройства.',
      AppLanguage.kz: 'Команда расталмады. Құрылғы күйін тексеріңіз.'
    },
    'command_sending': {
      AppLanguage.en: 'Sending command…',
      AppLanguage.ru: 'Отправка команды…',
      AppLanguage.kz: 'Команда жіберілуде…'
    },
    'no_readings': {
      AppLanguage.en: 'No sensor readings yet',
      AppLanguage.ru: 'Показаний датчиков пока нет',
      AppLanguage.kz: 'Датчик көрсеткіштері әлі жоқ'
    },
    'sign_out_failed': {
      AppLanguage.en: 'Could not sign out. Try again.',
      AppLanguage.ru: 'Не удалось выйти. Попробуйте снова.',
      AppLanguage.kz: 'Шығу мүмкін болмады. Қайталап көріңіз.',
    },
    'no_history': {
      AppLanguage.en: 'No readings in this period',
      AppLanguage.ru: 'За этот период показаний нет',
      AppLanguage.kz: 'Бұл кезеңде көрсеткіштер жоқ'
    },
    'unread_alert': {
      AppLanguage.en: 'unread alert',
      AppLanguage.ru: 'непрочитанное',
      AppLanguage.kz: 'оқылмаған'
    },
    'notifications_today': {
      AppLanguage.en: 'Today',
      AppLanguage.ru: 'Сегодня',
      AppLanguage.kz: 'Бүгін'
    },
    'notifications_yesterday': {
      AppLanguage.en: 'Yesterday',
      AppLanguage.ru: 'Вчера',
      AppLanguage.kz: 'Кеше'
    },
    'unread_alerts': {
      AppLanguage.en: 'unread alerts',
      AppLanguage.ru: 'непрочитанных',
      AppLanguage.kz: 'оқылмаған'
    },
    'notifications_all': {
      AppLanguage.en: 'All',
      AppLanguage.ru: 'Все',
      AppLanguage.kz: 'Барлығы'
    },
    'notifications_unread': {
      AppLanguage.en: 'Unread',
      AppLanguage.ru: 'Непрочитанные',
      AppLanguage.kz: 'Оқылмаған'
    },
    'notifications_alerts': {
      AppLanguage.en: 'Alerts',
      AppLanguage.ru: 'Предупреждения',
      AppLanguage.kz: 'Ескертулер'
    },
    'mark_all_read': {
      AppLanguage.en: 'Mark all read',
      AppLanguage.ru: 'Прочитать все',
      AppLanguage.kz: 'Барлығын оқу'
    },
    'account_title': {
      AppLanguage.en: 'Greenhouse account',
      AppLanguage.ru: 'Аккаунт теплицы',
      AppLanguage.kz: 'Жылыжай аккаунты',
    },
    'profile_owner': {
      AppLanguage.en: 'Erlan · Greenhouse owner',
      AppLanguage.ru: 'Ерлан · Владелец теплицы',
      AppLanguage.kz: 'Ерлан · Жылыжай иесі',
    },
    'profile_greenhouse': {
      AppLanguage.en: '800 m² · Greenhouse tomatoes',
      AppLanguage.ru: '800 м² · Тепличные томаты',
      AppLanguage.kz: '800 м² · Жылыжай қызанағы',
    },
    'cached_readings': {
      AppLanguage.en: 'View cached readings',
      AppLanguage.ru: 'Показать сохранённые данные',
      AppLanguage.kz: 'Сақталған деректерді көру',
    },
    'weekdays_short': {
      AppLanguage.en: 'Mon Tue Wed Thu Fri Sat Sun',
      AppLanguage.ru: 'Пн Вт Ср Чт Пт Сб Вс',
      AppLanguage.kz: 'Дс Сс Ср Бс Жм Сб Жс',
    },
    'show_bars': {
      AppLanguage.en: 'Show bars',
      AppLanguage.ru: 'Показать столбцы',
      AppLanguage.kz: 'Бағандарды көрсету',
    },
    'show_lines': {
      AppLanguage.en: 'Show lines',
      AppLanguage.ru: 'Показать линии',
      AppLanguage.kz: 'Сызықтарды көрсету',
    },
    'low_soil_moisture': {
      AppLanguage.en: 'Low soil moisture',
      AppLanguage.ru: 'Низкая влажность почвы',
      AppLanguage.kz: 'Топырақ ылғалы төмен',
    },
    'drought_threshold': {
      AppLanguage.en: 'Dry soil threshold',
      AppLanguage.ru: 'Порог засухи',
      AppLanguage.kz: 'Құрғақ топырақ шегі',
    },
    'heat_threshold': {
      AppLanguage.en: 'Overheating threshold',
      AppLanguage.ru: 'Порог перегрева',
      AppLanguage.kz: 'Қызып кету шегі',
    },
    'alert_freeze_title': {
      AppLanguage.en: 'Warning: Low temperature!',
      AppLanguage.ru: 'Предупреждение: Холодно!',
      AppLanguage.kz: 'Ескерту: Температура төмен!',
    },
    'min_temp_threshold': {
      AppLanguage.en: 'Min. temperature (heater)',
      AppLanguage.ru: 'Мин. температура (обогрев)',
      AppLanguage.kz: 'Мин. температура (жылыту)',
    },
    'temp_units_title': {
      AppLanguage.en: 'Temperature units',
      AppLanguage.ru: 'Единицы температуры',
      AppLanguage.kz: 'Температура бірлігі',
    },
    'schedule_and_tariffs_header': {
      AppLanguage.en: 'Schedule and energy tariffs',
      AppLanguage.ru: 'Расписание и тарифы энергии',
      AppLanguage.kz: 'Кесте және энергия тарифтері',
    },
    'watering_schedule_label': {
      AppLanguage.en: 'Watering schedule',
      AppLanguage.ru: 'Расписание полива',
      AppLanguage.kz: 'Суару кестесі',
    },
    'night_tariff_schedule_label': {
      AppLanguage.en: 'Off-peak night window',
      AppLanguage.ru: 'Ночной льготный тариф',
      AppLanguage.kz: 'Түнгі жеңілдік тарифі',
    },
    'day_tariff_label': {
      AppLanguage.en: 'Day tariff (₸/kWh)',
      AppLanguage.ru: 'Дневной тариф (₸/кВт⋅ч)',
      AppLanguage.kz: 'Күндізгі тариф (₸/кВт⋅сағ)',
    },
    'night_tariff_label': {
      AppLanguage.en: 'Night tariff (₸/kWh)',
      AppLanguage.ru: 'Ночной тариф (₸/кВт⋅ч)',
      AppLanguage.kz: 'Түнгі тариф (₸/кВт⋅сағ)',
    },
    'night_tariff_active_chip': {
      AppLanguage.en: 'Off-peak tariff active',
      AppLanguage.ru: 'Ночной тариф активен',
      AppLanguage.kz: 'Түнгі тариф белсенді',
    },
    'day_tariff_active_chip': {
      AppLanguage.en: 'Peak daytime tariff',
      AppLanguage.ru: 'Дневной пиковый тариф',
      AppLanguage.kz: 'Күндізгі пиктік тариф',
    },
  };

  String tr(String key) {
    if (!_localizedValues.containsKey(key)) return key;
    return _localizedValues[key]![language] ?? key;
  }

  String autoRuleSummary(
    double minSoil,
    double maxTemp, {
    String tempUnit = '°C',
  }) {
    final soil = minSoil.toStringAsFixed(0);
    final temp = maxTemp.toStringAsFixed(0);
    switch (language) {
      case AppLanguage.ru:
        return 'Полив при почве < $soil%, вентиляция > $temp$tempUnit';
      case AppLanguage.kz:
        return 'Топырақ < $soil% болса суару, > $temp$tempUnit желдету';
      case AppLanguage.en:
        return 'Watering < $soil% soil · Ventilation > $temp$tempUnit';
    }
  }
}
