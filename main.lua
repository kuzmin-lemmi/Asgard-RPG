-- Руна Истинного Зрения
os.execute("chcp 65001")

-- МОДУЛЬ 5: СОХРАНИТЬ НАСЛЕДИЕ
-- Урок 5.3: Главное меню, ResetGame() и завершённая архитектура игры

-- ╔══════════════════════════════════════════════════════════╗
-- ║  1. ДАННЫЕ (Таблицы и состояние игры)                    ║
-- ╚══════════════════════════════════════════════════════════╝

local player = {
    name = "",
    health = 100,
    maxHealth = 100,
    actionPoints = 4,
    maxActionPoints = 4,
    strength = 1,
    tech = 1,
    luck = 1,
    isAlive = true,
    inventory = {
        aid_kits = 2,
        key_cards = 0,
        tunnel_codes = 0
    }
}

local itemNames = {
    aid_kits = "Аптечки",
    key_cards = "Ключ-карты",
    tunnel_codes = "Коды доступа"
}

-- Враги Уровня 1
local sentryScout = {
    name = "Дрон-Разведчик",
    health = 20,
    maxHealth = 20,
    damage = 6,
    isAlive = true
}

local rustyDrone = {
    name = "Ржавый Дрон-Санитар",
    health = 30,
    maxHealth = 30,
    damage = 8,
    isAlive = true
}

local perimeterWave = { sentryScout, rustyDrone }

-- Враги Уровня 2
local mutantRat1 = {
    name = "Мутировавшая Крыса-Разведчик",
    health = 20,
    maxHealth = 20,
    damage = 6,
    isAlive = true
}

local mutantRat2 = {
    name = "Матёрая Крыса-Мутант",
    health = 25,
    maxHealth = 25,
    damage = 7,
    isAlive = true
}

local livingBlocksWave = { mutantRat1, mutantRat2 }

-- Враг Уровня 3
local riftGuardian = {
    name = "Излом-Страж",
    health = 55,
    maxHealth = 55,
    damage = 10,
    isAlive = true
}

-- Босс Уровня 4
local coreWarden = {
    name = "Смотритель Ядра",
    health = 100,
    maxHealth = 100,
    damage = 10,
    enrageThreshold = 50,
    enrageBonus = 5,
    isAlive = true
}

local current_level = 1

-- ╔══════════════════════════════════════════════════════════╗
-- ║  2. ФУНКЦИИ (Чертежи движка)                             ║
-- ╚══════════════════════════════════════════════════════════╝

-- --- Вспомогательные инструменты, сброс и сохранения ---

local function ClearScreen()
    if package.config:sub(1, 1) == "\\" then
        os.execute("cls")
    else
        os.execute("clear")
    end
end

local function ResetGame()
    player.name = ""
    player.health = 100
    player.maxHealth = 100
    player.actionPoints = 4
    player.maxActionPoints = 4
    player.strength = 1
    player.tech = 1
    player.luck = 1
    player.isAlive = true
    player.inventory.aid_kits = 2
    player.inventory.key_cards = 0
    player.inventory.tunnel_codes = 0
    current_level = 1
end

local function ShowInventory()
    print("--- ИНВЕНТАРЬ ---")
    for key, amount in pairs(player.inventory) do
        local label = itemNames[key] or key
        print("[" .. label .. "]: " .. amount)
    end
end

local function SaveGame()
    local file = io.open("savegame.dat", "w")
    if file ~= nil then
        file:write(player.name .. "\n")
        file:write(player.health .. "\n")
        file:write(player.maxHealth .. "\n")
        file:write(player.strength .. "\n")
        file:write(player.tech .. "\n")
        file:write(player.luck .. "\n")
        file:write(player.inventory.aid_kits .. "\n")
        file:write(player.inventory.key_cards .. "\n")
        file:write(player.inventory.tunnel_codes .. "\n")
        file:write(current_level .. "\n")
        file:close()
        print("\n[💾 Прогресс сохранён в savegame.dat (Уровень " .. current_level .. ")]")
        return true
    else
        print("\n[!!! ОШИБКА: не удалось записать savegame.dat]")
        return false
    end
end

local function LoadGame()
    local file = io.open("savegame.dat", "r")
    if file == nil then
        return false
    end

    local loadedName = file:read("*l")
    local loadedHealth = tonumber(file:read("*l"))
    local loadedMaxHealth = tonumber(file:read("*l"))
    local loadedStrength = tonumber(file:read("*l"))
    local loadedTech = tonumber(file:read("*l"))
    local loadedLuck = tonumber(file:read("*l"))
    local loadedAidKits = tonumber(file:read("*l"))
    local loadedKeyCards = tonumber(file:read("*l"))
    local loadedTunnelCodes = tonumber(file:read("*l"))
    local loadedLevel = tonumber(file:read("*l"))
    file:close()

    if loadedName == nil or loadedHealth == nil or loadedMaxHealth == nil
        or loadedStrength == nil or loadedTech == nil or loadedLuck == nil
        or loadedAidKits == nil or loadedKeyCards == nil or loadedTunnelCodes == nil
        or loadedLevel == nil
        or loadedHealth <= 0 or loadedHealth > loadedMaxHealth
        or loadedLevel < 1 or loadedLevel > 5 then
        print("\n[⚠️ Файл savegame.dat повреждён.]")
        return false
    end

    player.name = loadedName
    player.health = loadedHealth
    player.maxHealth = loadedMaxHealth
    player.strength = loadedStrength
    player.tech = loadedTech
    player.luck = loadedLuck
    player.inventory.aid_kits = loadedAidKits
    player.inventory.key_cards = loadedKeyCards
    player.inventory.tunnel_codes = loadedTunnelCodes
    player.isAlive = true
    player.actionPoints = player.maxActionPoints
    current_level = loadedLevel

    print("\n[📂 Сохранение загружено: " .. player.name .. " | Уровень " .. current_level .. "]")
    return true
end

local function CheckSkill(skillValue, statName)
    local difficulty = math.random(1, 10)
    print("Сложность: " .. difficulty .. " | Твоя " .. statName .. ": " .. skillValue)

    if skillValue >= difficulty then
        return true
    end
    return false
end

local function ShowCombatStats(currentEnemy)
    if currentEnemy.health < 0 then
        currentEnemy.health = 0
    end

    print("\nГЕРОЙ: " .. player.health .. " HP | ОД: " .. player.actionPoints .. " | Аптечки: " .. player.inventory.aid_kits)
    print("ВРАГ (" .. currentEnemy.name .. "): " .. currentEnemy.health .. " HP")

    print("+----------------------- ДЕЙСТВИЯ -----------------------+")
    print("| [1] Атака (2 ОД)                                       |")
    print("| [2] Использовать аптечку (3 ОД)                        |")
    print("| [3] Закончить ход                                      |")
    print("+--------------------------------------------------------+")
end

local function EnemyTurn(currentEnemy)
    print("\n...Ход противника: " .. currentEnemy.name .. "...")

    local damage = currentEnemy.damage
    if currentEnemy.enrageThreshold ~= nil and currentEnemy.health <= currentEnemy.enrageThreshold then
        local bonus = currentEnemy.enrageBonus or 0
        damage = damage + bonus
        print(">>> ПЕРЕГРУЗКА ЯДРА! " .. currentEnemy.name .. " усиливает атаку!")
    end

    player.health = player.health - damage

    if player.health < 0 then
        player.health = 0
    end

    print(">>> " .. currentEnemy.name .. " атакует и наносит " .. damage .. " урона.")

    if player.health <= 0 then
        print(">>> ВАШ АВАТАР ПОВЕРЖЕН! СИГНАЛ ПОТЕРЯН...")
        player.isAlive = false
    else
        print("У вас осталось " .. player.health .. " HP.")
    end
end

-- --- Боевая система ---

local function StartCombat(currentEnemy)
    currentEnemy.health = currentEnemy.maxHealth
    currentEnemy.isAlive = true

    print("\n========================================")
    print("      ⚠️ ОБНАРУЖЕНА УГРОЗА")
    print("========================================")
    print("Противник: " .. currentEnemy.name)
    print("Здоровье врага: " .. currentEnemy.health)
    print("========================================")

    while player.isAlive == true and currentEnemy.isAlive == true do

        -- ХОД ИГРОКА
        player.actionPoints = player.maxActionPoints

        print("\n========================================")
        print("      ХОД НАСЛЕДНИКА | ОД: " .. player.actionPoints)
        print("========================================")

        while player.actionPoints > 0 and currentEnemy.isAlive == true do

            ShowCombatStats(currentEnemy)

            io.write("> Введите номер действия: ")
            local choice = io.read()

            if choice == "1" then

                if player.actionPoints >= 2 then
                    player.actionPoints = player.actionPoints - 2

                    local damage = player.strength + player.luck
                    local critical_hit = false

                    if math.random(100) <= player.luck then
                        critical_hit = true
                        damage = damage * 2
                    end

                    currentEnemy.health = currentEnemy.health - damage

                    if currentEnemy.health < 0 then
                        currentEnemy.health = 0
                    end

                    if critical_hit == true then
                        print("\n>>> КРИТИЧЕСКИЙ УДАР!")
                    else
                        print("\n>>> АТАКА!")
                    end
                    print("Вы нанесли " .. damage .. " урона.")

                    if currentEnemy.health <= 0 then
                        print(">>> " .. currentEnemy.name .. " повержен!")
                        currentEnemy.isAlive = false
                        break
                    else
                        print("У врага осталось " .. currentEnemy.health .. " HP.")
                    end

                else
                    print("\n>>> НЕДОСТАТОЧНО ОД ДЛЯ АТАКИ!")
                    break
                end

            elseif choice == "2" then

                if player.actionPoints >= 3 then
                    if player.inventory.aid_kits > 0 then
                        player.actionPoints = player.actionPoints - 3
                        player.inventory.aid_kits = player.inventory.aid_kits - 1

                        local healAmount = 25
                        player.health = player.health + healAmount

                        if player.health > player.maxHealth then
                            player.health = player.maxHealth
                        end

                        print("\n>>> ЛЕЧЕНИЕ! Использована аптечка (+25 HP).")
                        print("Здоровье: " .. player.health .. " HP | Осталось аптечек: " .. player.inventory.aid_kits)
                    else
                        print("\n>>> ОШИБКА: АПТЕЧЕК НЕТ!")
                    end
                else
                    print("\n>>> НЕДОСТАТОЧНО ОД ДЛЯ АПТЕЧКИ!")
                end

            elseif choice == "3" then

                print("\n>>> Вы завершаете ход.")
                break

            else

                print("\n>>> НЕИЗВЕСТНАЯ КОМАНДА!")
                print("Вы замешкались и потеряли 1 ОД.")
                player.actionPoints = player.actionPoints - 1

            end

            if player.actionPoints <= 0 then
                print("\n...Очки Действий иссякли...")
            end
        end

        print("\n--- ХОД ИГРОКА ЗАВЕРШЁН ---")

        -- ХОД ПРОТИВНИКА
        if currentEnemy.isAlive == true then
            EnemyTurn(currentEnemy)
        end
    end

    -- ИТОГИ БОЯ
    print("\n========================================")
    print("      БОЙ ОКОНЧЕН")
    print("========================================")

    if player.isAlive == true then
        print("ПОБЕДА! " .. currentEnemy.name .. " лежит у ваших ног.")
    else
        print("ПОРАЖЕНИЕ. Ваш Аватар деактивирован.")
    end

    print("========================================")
    return player.isAlive
end

local function StartWave(enemyList)
    local total = #enemyList
    print("\n========================================")
    print("   ⚠️ ОБНАРУЖЕНА ВОЛНА ВРАГОВ: " .. total)
    print("========================================")

    for i, currentEnemy in ipairs(enemyList) do
        print("\n>>> ПРОТИВНИК " .. i .. " ИЗ " .. total .. ": " .. currentEnemy.name)
        local victory = StartCombat(currentEnemy)

        if victory == false then
            return false
        end
    end

    print("\n>>> ВОЛНА ЗАЧИЩЕНА! Все враги (" .. total .. ") повержены.")
    return true
end

-- --- Подготовка Аватара ---

local function CreateAvatar()
    io.write("...Система активна. Введите имя Наследника: ")
    player.name = io.read()

    local skillPoints = 10

    print("\nДобро пожаловать, " .. player.name .. "!")
    print("Очков для распределения: " .. skillPoints)

    -- Сила
    io.write("\nВложить в СИЛУ: ")
    local points = tonumber(io.read())
    player.strength = player.strength + points
    skillPoints = skillPoints - points

    -- Техника
    print("Осталось очков: " .. skillPoints)
    io.write("Вложить в ТЕХНИКУ: ")
    points = tonumber(io.read())
    player.tech = player.tech + points
    skillPoints = skillPoints - points

    -- Удача
    print("Осталось очков: " .. skillPoints)
    io.write("Вложить в УДАЧУ: ")
    points = tonumber(io.read())
    player.luck = player.luck + points
    skillPoints = skillPoints - points
end

local function ShowDossier()
    print("\n========================================")
    print("      ДОСЬЕ НАСЛЕДНИКА: " .. player.name)
    print("========================================")
    print("[ЗДОРОВЬЕ]: " .. player.health)
    print("[ОЧКИ ДЕЙСТВИЙ]: " .. player.actionPoints)
    ShowInventory()
    print("----------------------------------------")
    print("[СИЛА]: " .. player.strength)
    print("[ТЕХНИКА]: " .. player.tech)
    print("[УДАЧА]: " .. player.luck)
    print("========================================")

    io.write("\nНажмите Enter, чтобы продолжить...")
    io.read()

    ClearScreen()
end

-- --- Экраны завершения ---

local function ShowFinalSummary(endingTitle)
    print("\n========================================")
    print("      ХРОНИКА ЗАВЕРШЕНА")
    print("========================================")
    print("Наследник: " .. player.name)
    print("Полученная концовка: " .. endingTitle)
    print("Финальное здоровье: " .. player.health .. "/" .. player.maxHealth .. " HP")
    print("СИЛА: " .. player.strength .. " | ТЕХНИКА: " .. player.tech .. " | УДАЧА: " .. player.luck)
    ShowInventory()
    print("========================================")
    print("   СПАСИБО ЗА ПРОХОЖДЕНИЕ «НАСЛЕДИЯ АСГАРДА»!")
    print("========================================")
end

local function ShowGameOver()
    print("\n========================================")
    print("   СИГНАЛ АВАТАРА ПОТЕРЯН (GAME OVER)")
    print("========================================")
    print("Наследник: " .. player.name)
    print("Вылазка прервана на Уровне " .. current_level .. ".")
    print("Попробуй распределить характеристики иначе или беречь аптечки!")
    print("========================================")
end

-- --- Сценарии уровней ---

local function PlayLevel1()
    print("\n========================================")
    print("      УРОВЕНЬ 1: ВНЕШНИЙ ПЕРИМЕТР")
    print("========================================")

    print("\nЛедяной ветер бьёт в лицо и забивает снег под воротник.")
    print("Перед тобой КПП Внешнего Периметра горы Асгард.")
    print("Стальные ворота заклинило, их створки покрыты коркой льда.")
    print("Рядом на стене тускло мерцает экран старого терминала.")

    local level1_cleared = false

    while level1_cleared == false and player.isAlive == true do

        local pathOpened = false
        local levelChoice = ""

        while levelChoice ~= "1" and levelChoice ~= "2" do
            print("\nЧТО ДЕЛАЕМ?")
            print("[1] Заняться заклинившей дверью (СИЛА)")
            print("[2] Подключиться к терминалу (ТЕХНИКА)")
            print("[s] Сохранить прогресс")
            io.write("\nТвой выбор: ")
            levelChoice = io.read()

            if levelChoice == nil then
                print("\nВвод завершён.")
                break
            end

            if levelChoice == "1" then
                print("\n>>> ВЫБОР: ДВЕРЬ")
                print("Ты упираешься плечом в холодный металл. Механизм заперт намертво.")

                if CheckSkill(player.strength, "СИЛА") == true then
                    print("С оглушительным скрежетом засов ломается.")
                    print(">>> ПУТЬ ОТКРЫТ")
                    pathOpened = true
                else
                    print("Дверь не поддаётся. Ты лишь сбил иней с петель.")
                    print(">>> ПУТЬ ЗАБЛОКИРОВАН")
                    io.write("\nНажмите Enter, чтобы попробовать снова...")
                    io.read()
                end

            elseif levelChoice == "2" then
                print("\n>>> ВЫБОР: ТЕРМИНАЛ")
                print("Ты стираешь иней с панели. Экран вспыхивает и просит код доступа.")

                if CheckSkill(player.tech, "ТЕХНИКА") == true then
                    print("На экране вспыхивает: ДОСТУП РАЗРЕШЁН. Замок щёлкает.")
                    print(">>> ПУТЬ ОТКРЫТ")
                    pathOpened = true
                else
                    print("На экране вспыхивает: ДОСТУП ЗАБЛОКИРОВАН.")
                    print(">>> ПУТЬ ЗАБЛОКИРОВАН")
                    io.write("\nНажмите Enter, чтобы попробовать снова...")
                    io.read()
                end

            elseif levelChoice == "s" then
                SaveGame()

            else
                print("\n>>> НЕИЗВЕСТНАЯ КОМАНДА!")
                print("Ветер воет сильнее. Стоять на месте нельзя — нужно действовать.")
            end
        end

        if levelChoice == nil then
            break
        end

        -- БОЙ ЗА КПП (ВОЛНА ВРАГОВ) И НАГРАДА
        if pathOpened == true then
            io.write("\nНажмите Enter, чтобы войти за КПП...")
            io.read()

            local victory = StartWave(perimeterWave)

            if victory == true then
                print("\nНа корпусе поверженного дрона ты находишь КЛЮЧ-КАРТУ Внешнего Периметра!")
                player.inventory.key_cards = player.inventory.key_cards + 1
                level1_cleared = true
            end
        end
    end

    -- ИТОГ УРОВНЯ 1
    print("\n========================================")
    if level1_cleared == true then
        print("   УРОВЕНЬ 1 «ВНЕШНИЙ ПЕРИМЕТР» ПРОЙДЕН!")
        print("   HP: " .. player.health .. " | Ключ-карты: " .. player.inventory.key_cards .. " | Аптечки: " .. player.inventory.aid_kits)
    else
        print("   ВЫЛАЗКА ПРЕРВАНА.")
    end
    print("========================================")

    return level1_cleared
end

local function PlayLevel2()
    print("\n========================================")
    print("      УРОВЕНЬ 2: ЖИЛЫЕ БЛОКИ")
    print("========================================")
    print("\nЗа КПП тянутся полутёмные коридоры старых общежитий Асгарда.")
    print("Слева мерцает дверь запертого медпункта, а впереди — разграбленная столовая.")

    local choice = ""
    while choice ~= "1" and choice ~= "2" do
        print("\nЧТО ДЕЛАЕМ?")
        print("[1] Попробовать вскрыть медпункт (ТЕХНИКА)")
        print("[2] Идти сразу в столовую")
        io.write("\nТвой выбор: ")
        choice = io.read()

        if choice == nil then
            return false
        end

        if choice == "1" then
            print("\n>>> ПОПЫТКА ВСКРЫТИЯ МЕДПУНКТА")
            if CheckSkill(player.tech, "ТЕХНИКА") == true then
                print("Замок щёлкает! Внутри ты находишь запасную АПТЕЧКУ (+1).")
                player.inventory.aid_kits = player.inventory.aid_kits + 1
            else
                print("Панель медпункта искрит и гаснет. Времени нет — двигаемся дальше.")
            end
        elseif choice == "2" then
            print("\nТы проходишь мимо медпункта прямо к дверям столовой.")
        else
            print("\n>>> НЕИЗВЕСТНАЯ КОМАНДА!")
        end
    end

    print("\nВ столовой слышен скрежет когтей: из-за опрокинутых столов бросается стая мутантов!")
    io.write("\nНажмите Enter, чтобы вступить в бой...")
    io.read()

    local victory = StartWave(livingBlocksWave)

    if victory == true then
        print("\nОбыскав столовую, ты находишь КОД ДОСТУПА К ТЕХ-ТОННЕЛЯМ (+1) и АПТЕЧКУ (+1)!")
        player.inventory.tunnel_codes = player.inventory.tunnel_codes + 1
        player.inventory.aid_kits = player.inventory.aid_kits + 1
        ShowInventory()
        print("========================================")
        print("   УРОВЕНЬ 2 «ЖИЛЫЕ БЛОКИ» ПРОЙДЕН!")
        print("========================================")
        return true
    end

    return false
end

local function PlayLevel3()
    print("\n========================================")
    print("      УРОВЕНЬ 3: ТЕХНИЧЕСКИЕ ТОННЕЛИ")
    print("========================================")
    print("\nПеред тобой массивная гермодверь с двойным замком.")
    print("Считыватель требует КЛЮЧ-КАРТУ Периметра и КОД ДОСТУПА тоннелей.")

    if player.inventory.key_cards <= 0 or player.inventory.tunnel_codes <= 0 then
        print("\n!!! ДОСТУП ЗАБЛОКИРОВАН !!!")
        if player.inventory.key_cards <= 0 then
            print("- Не хватает КЛЮЧ-КАРТЫ (Уровень 1)")
        end
        if player.inventory.tunnel_codes <= 0 then
            print("- Не хватает КОДА ДОСТУПА (Уровень 2)")
        end
        return false
    end

    print("\n>>> КЛЮЧ-КАРТА И КОД ПРИНЯТЫ! Гермодверь с гулом уходит в стену.")
    print("В конце тоннеля у лифта к Ядру тебя ждёт массивный ИЗЛОМ-СТРАЖ!")
    io.write("\nНажмите Enter, чтобы начать бой со Стражем...")
    io.read()

    local victory = StartCombat(riftGuardian)

    if victory == true then
        print("\n========================================")
        print("   УРОВЕНЬ 3 «ТЕХНИЧЕСКИЕ ТОННЕЛИ» ПРОЙДЕН!")
        print("   Излом-Страж повержен — лифт к Ядру свободен!")
        print("========================================")
        return true
    end

    return false
end

local function PlayLevel4()
    print("\n========================================")
    print("      УРОВЕНЬ 4: ДИСПЕТЧЕРСКАЯ ЯДРА")
    print("========================================")
    print("\nЛифт доставляет тебя в гулкий зал, где в центре пульсирует Источник.")
    print("Перед главным шлюзом стоит служебный терминал — последний шанс подготовиться.")

    local prepChoice = ""
    while prepChoice ~= "1" and prepChoice ~= "2" and prepChoice ~= "3" do
        print("\nПОДГОТОВКА ПЕРЕД БОССОМ:")
        print("[1] Откалибровать экзоскелет (СИЛА -> +2 к Силе)")
        print("[2] Подключить резервный медмодуль (ТЕХНИКА -> +30 HP и +1 аптечка)")
        print("[3] Войти сразу в зал Ядра")
        io.write("\nТвой выбор: ")
        prepChoice = io.read()

        if prepChoice == nil then
            return false
        end

        if prepChoice == "1" then
            if CheckSkill(player.strength, "СИЛА") == true then
                player.strength = player.strength + 2
                print(">>> УСИЛЕНИЕ! Твоя Сила выросла до " .. player.strength .. ".")
            else
                print(">>> КАЛИБРОВКА ПРОВАЛЕНА. Приводы не откликнулись.")
            end
        elseif prepChoice == "2" then
            if CheckSkill(player.tech, "ТЕХНИКА") == true then
                player.health = player.health + 30
                if player.health > player.maxHealth then
                    player.health = player.maxHealth
                end
                player.inventory.aid_kits = player.inventory.aid_kits + 1
                print(">>> МЕДМОДУЛЬ АКТИВИРОВАН! HP: " .. player.health .. " | Аптечки: " .. player.inventory.aid_kits)
            else
                print(">>> МЕДМОДУЛЬ ЗАБЛОКИРОВАН.")
            end
        elseif prepChoice == "3" then
            print("\nТы без промедления открываешь шлюз зала Ядра.")
        else
            print("\n>>> НЕИЗВЕСТНАЯ КОМАНДА!")
        end
    end

    print("\nИз тени терминала шагает гигантский силуэт — СМОТРИТЕЛЬ ЯДРА активируется!")
    io.write("\nНажмите Enter, чтобы начать финальную битву...")
    io.read()

    local victory = StartCombat(coreWarden)

    if victory == true then
        print("\n========================================")
        print("   СМОТРИТЕЛЬ ЯДРА ПОВЕРЖЕН!")
        print("   Путь к главному терминалу Источника свободен!")
        print("========================================")
        return true
    end

    return false
end

local function PlayEnding()
    print("\n========================================")
    print("    ПРОТОКОЛ «ИСТОЧНИК»: ФИНАЛЬНЫЙ ВЫБОР")
    print("========================================")
    print("\nТы прикладываешь амулет Каэлана к главной консоли.")
    print("На экране оживает запись, ждавшая тебя сотни лет:")
    print("«Наследник... Разрыв нельзя просто запереть навсегда.")
    print("  Но у тебя есть выбор, которого не было у меня.»")

    print("\nНа консоли загораются два рубильника:")
    print("[1] УКРЕПИТЬ ПЕЧАТЬ (безопасный путь: спасёт Оплот, но отложит угрозу)")
    print("[2] АКТИВИРОВАТЬ ГАРМОНИЗАЦИЮ (рискованный путь: зависит от ТЕХНИКИ + УДАЧИ)")

    local finalChoice = ""
    while finalChoice ~= "1" and finalChoice ~= "2" do
        io.write("\nТвой финальный выбор (1 или 2): ")
        finalChoice = io.read()

        if finalChoice == nil then
            return nil
        end

        if finalChoice ~= "1" and finalChoice ~= "2" then
            print(">>> Введите 1 или 2.")
        end
    end

    if finalChoice == "1" then
        print("\n>>> КОНЦОВКА 1: ПЕЧАТЬ")
        print("Амулет вспыхивает ровным синим светом, запечатывая Источник.")
        print("Гора Асгард затихает. Твой Оплот спасён, и ты возвращаешься героем.")
        print("...но в глубине горы Изнанка продолжает ждать своего часа.")
        return "ПЕЧАТЬ"
    else
        if player.tech + player.luck >= 8 then
            print("\n>>> КОНЦОВКА 2: ИСТИННАЯ ГАРМОНИЗАЦИЯ")
            print("Твоего мастерства и удачи хватает, чтобы удержать поток энергии!")
            print("Асгард наполняется чистым светом: хаос и Источник сплетаются воедино.")
            print("Выйдя из горы, ты видишь, как тает лёд и на скалах пробивается трава.")
            return "ИСТИННАЯ ГАРМОНИЗАЦИЯ"
        else
            print("\n>>> КОНЦОВКА 3: ЦЕНА РИСКА")
            print("Протокол срабатывает на пределе — энергии едва хватает для стабилизации.")
            print("Зал содрогается от перегрузки, и ты едва успеваешь выбраться к лифту.")
            print("Разрыв ослаб, но миру предстоит долгий путь восстановления.")
            return "ЦЕНА РИСКА"
        end
    end
end

-- --- Главный игровой цикл и Главное меню ---

local function RunGame()
    local game_running = true
    local finalEnding = nil

    while game_running == true and player.isAlive == true do
        if current_level == 1 then
            local passed = PlayLevel1()
            if passed == true then
                current_level = 2
                SaveGame()
            else
                game_running = false
            end
        elseif current_level == 2 then
            local passed = PlayLevel2()
            if passed == true then
                current_level = 3
                SaveGame()
            else
                game_running = false
            end
        elseif current_level == 3 then
            local passed = PlayLevel3()
            if passed == true then
                current_level = 4
                SaveGame()
            else
                game_running = false
            end
        elseif current_level == 4 then
            local passed = PlayLevel4()
            if passed == true then
                current_level = 5
                SaveGame()
            else
                game_running = false
            end
        elseif current_level == 5 then
            finalEnding = PlayEnding()
            game_running = false
        else
            game_running = false
        end
    end

    if finalEnding ~= nil then
        ShowFinalSummary(finalEnding)
    elseif player.isAlive == false then
        ShowGameOver()
    end
end

local function ShowMainMenu()
    while true do
        print("\n╔════════════════════════════════════════╗")
        print("║    НАСЛЕДИЕ АСГАРДА: ГЛАВНОЕ МЕНЮ      ║")
        print("╠════════════════════════════════════════╣")
        print("║  [1] Новая игра                        ║")
        print("║  [2] Продолжить игру                   ║")
        print("║  [3] Выход                             ║")
        print("╚════════════════════════════════════════╝")

        io.write("\nВыберите пункт: ")
        local menuChoice = io.read()

        if menuChoice == nil or menuChoice == "3" then
            print("\nТерминал Асгарда переходит в спящий режим. До встречи!")
            break
        elseif menuChoice == "1" then
            ResetGame()
            CreateAvatar()
            ShowDossier()
            RunGame()
            io.write("\nНажмите Enter, чтобы вернуться в Главное меню...")
            io.read()
            ClearScreen()
        elseif menuChoice == "2" then
            if LoadGame() == true then
                print("\n>>> С возвращением, " .. player.name .. "! Продолжаем с Уровня " .. current_level .. ".")
                ShowDossier()
                RunGame()
                io.write("\nНажмите Enter, чтобы вернуться в Главное меню...")
                io.read()
                ClearScreen()
            else
                print("\n>>> Сохранение не найдено или повреждено. Начните Новую игру.")
            end
        else
            print("\n>>> Неизвестная команда. Введите 1, 2 или 3.")
        end
    end
end

-- ╔══════════════════════════════════════════════════════════╗
-- ║  3. ТОЧКА ВХОДА (Запуск программы)                       ║
-- ╚══════════════════════════════════════════════════════════╝

ShowMainMenu()
