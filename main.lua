-- Руна Истинного Зрения
os.execute("chcp 65001")

-- МОДУЛЬ 3: ИНЖЕНЕРНЫЙ ПОДХОД
-- Урок 3.4: Главный игровой цикл (Данные -> Функции -> Точка входа RunGame)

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
        key_cards = 0
    }
}

local rustyDrone = {
    name = "Ржавый Дрон-Санитар",
    health = 30,
    maxHealth = 30,
    damage = 8,
    isAlive = true
}

local current_level = 1

-- ╔══════════════════════════════════════════════════════════╗
-- ║  2. ФУНКЦИИ (Чертежи движка)                             ║
-- ╚══════════════════════════════════════════════════════════╝

-- --- Вспомогательные инструменты ---

local function ClearScreen()
    if package.config:sub(1, 1) == "\\" then
        os.execute("cls")
    else
        os.execute("clear")
    end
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
    print("[АПТЕЧКИ]: " .. player.inventory.aid_kits)
    print("[КЛЮЧ-КАРТЫ]: " .. player.inventory.key_cards)
    print("----------------------------------------")
    print("[СИЛА]: " .. player.strength)
    print("[ТЕХНИКА]: " .. player.tech)
    print("[УДАЧА]: " .. player.luck)
    print("========================================")

    io.write("\nНажмите Enter, чтобы продолжить...")
    io.read()

    ClearScreen()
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

            else
                print("\n>>> НЕИЗВЕСТНАЯ КОМАНДА!")
                print("Ветер воет сильнее. Стоять на месте нельзя — нужно действовать.")
            end
        end

        if levelChoice == nil then
            break
        end

        -- БОЙ ЗА КПП И НАГРАДА
        if pathOpened == true then
            io.write("\nНажмите Enter, чтобы войти за КПП...")
            io.read()

            local victory = StartCombat(rustyDrone)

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
        print("   Ключ-карты: " .. player.inventory.key_cards .. " | Аптечки: " .. player.inventory.aid_kits .. " | HP: " .. player.health)
    else
        print("   ВЫЛАЗКА ПРЕРВАНА. Ключ-карты: " .. player.inventory.key_cards)
    end
    print("========================================")

    return level1_cleared
end

-- --- Главный игровой цикл ---

local function RunGame()
    CreateAvatar()
    ShowDossier()

    local game_running = true

    while game_running == true and player.isAlive == true do
        if current_level == 1 then
            local passed = PlayLevel1()
            if passed == true then
                current_level = 2
            else
                game_running = false
            end
        else
            print("\n========================================")
            print("   ВСЕ ДОСТУПНЫЕ УРОВНИ ПРОЙДЕНЫ!")
            print("   Впереди — глубины Асгарда (Уровень " .. current_level .. ").")
            print("========================================")
            game_running = false
        end
    end
end

-- ╔══════════════════════════════════════════════════════════╗
-- ║  3. ТОЧКА ВХОДА (Запуск игры)                            ║
-- ╚══════════════════════════════════════════════════════════╝

RunGame()
