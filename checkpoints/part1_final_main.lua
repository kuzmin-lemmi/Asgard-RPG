-- Руна Истинного Зрения
os.execute("chcp 65001")

-- МОДУЛЬ 3: ПРОТОТИП "АРЕНА"
-- Урок 3.5: Условия Победы и ИИ Противника

-- ╔══════════════════════════════════════════════════════════╗
-- ║  ЯДРО ПРОГРАММЫ                                          ║
-- ╚══════════════════════════════════════════════════════════╝

-- ====================================
-- 1. СОЗДАНИЕ ТАБЛИЦ (Досье)
-- ====================================

local player = {
    name = "",
    health = 100,
    maxHealth = 100,
    actionPoints = 4,
    maxActionPoints = 4,
    strength = 1,
    tech = 1,
    luck = 1,
    isAlive = true
}

local enemy = {
    name = "Ржавый Дрон-Санитар",
    health = 30,
    damage = 8,
    isAlive = true
}

-- ====================================
-- 2. ИНИЦИАЛИЗАЦИЯ АВАТАРА
-- ====================================

io.write("...Система активна. Введите имя Наследника: ")
player.name = io.read()

local skillPoints = 10

print("\nДобро пожаловать, " .. player.name .. "!")
print("Очков для распределения: " .. skillPoints)

-- ====================================
-- 3. РАСПРЕДЕЛЕНИЕ ОЧКОВ
-- ====================================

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

-- ====================================
-- 4. ФИНАЛЬНОЕ ДОСЬЕ
-- ====================================

print("\n========================================")
print("      ДОСЬЕ НАСЛЕДНИКА: " .. player.name)
print("========================================")
print("[ЗДОРОВЬЕ]: " .. player.health)
print("[ОЧКИ ДЕЙСТВИЙ]: " .. player.actionPoints)
print("----------------------------------------")
print("[СИЛА]: " .. player.strength)
print("[ТЕХНИКА]: " .. player.tech)
print("[УДАЧА]: " .. player.luck)
print("========================================")

-- ====================================
-- 5. ПОДТВЕРЖДЕНИЕ И ОЧИСТКА
-- ====================================

io.write("\nНажмите Enter, чтобы продолжить...")
io.read()

if package.config:sub(1,1) == "\\" then
    os.execute("cls")
else
    os.execute("clear")
end

-- ╔══════════════════════════════════════════════════════════╗
-- ║  РАБОЧАЯ ЗОНА                                            ║
-- ╚══════════════════════════════════════════════════════════╝

-- ====================================
-- 6. НАЧАЛО БОЯ
-- ====================================

print("\n========================================")
print("      ⚠️ ОБНАРУЖЕНА УГРОЗА")
print("========================================")
print("Противник: " .. enemy.name)
print("Здоровье врага: " .. enemy.health)
print("========================================")

-- ====================================
-- 7. ГЛАВНЫЙ БОЕВОЙ ЦИКЛ
-- ====================================

while player.isAlive == true and enemy.isAlive == true do

    -- ====================================
    -- ХОД ИГРОКА
    -- ====================================

    player.actionPoints = player.maxActionPoints

    print("\n========================================")
    print("      ХОД НАСЛЕДНИКА | ОД: " .. player.actionPoints)
    print("========================================")

    while player.actionPoints > 0 and enemy.isAlive == true do

        -- HUD
        print("\nГЕРОЙ: " .. player.health .. " HP | ОД: " .. player.actionPoints)
        print("ВРАГ: " .. enemy.health .. " HP")

        -- Меню действий
        print("+----------------------- ДЕЙСТВИЯ -----------------------+")
        print("| [1] Атака (2 ОД)                                       |")
        print("| [2] Закончить ход                                      |")
        print("+--------------------------------------------------------+")

        io.write("> Введите номер действия: ")
        local choice = io.read()

        if choice == "1" then

            if player.actionPoints >= 2 then
                player.actionPoints = player.actionPoints - 2

                local damage = player.strength + player.luck
                enemy.health = enemy.health - damage

                if enemy.health < 0 then
                    enemy.health = 0
                end

                print("\n>>> АТАКА!")
                print("Вы нанесли " .. damage .. " урона.")

                if enemy.health <= 0 then
                    print(">>> " .. enemy.name .. " повержен!")
                    enemy.isAlive = false
                    break
                else
                    print("У врага осталось " .. enemy.health .. " HP.")
                end

            else
                print("\n>>> НЕДОСТАТОЧНО ОД ДЛЯ АТАКИ!")
                break
            end

        elseif choice == "2" then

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

    -- ====================================
    -- ХОД ПРОТИВНИКА
    -- ====================================

    if enemy.isAlive == true then

        print("\n...Ход противника: " .. enemy.name .. "...")

        local damage = enemy.damage
        player.health = player.health - damage

        if player.health < 0 then
            player.health = 0
        end

        print(">>> " .. enemy.name .. " атакует и наносит " .. damage .. " урона.")

        if player.health <= 0 then
            print(">>> ВАШ АВАТАР ПОВЕРЖЕН! СИГНАЛ ПОТЕРЯН...")
            player.isAlive = false
        else
            print("У вас осталось " .. player.health .. " HP.")
        end
    end
end

-- ====================================
-- 8. ФИНАЛЬНЫЕ ИТОГИ
-- ====================================

print("\n========================================")
print("      БОЙ ОКОНЧЕН")
print("========================================")

if player.isAlive == true then
    print("ПОБЕДА! " .. enemy.name .. " лежит у ваших ног.")
else
    print("ПОРАЖЕНИЕ. Ваш Аватар деактивирован.")
end

print("========================================")
