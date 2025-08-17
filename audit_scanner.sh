#!/bin/bash

# VivaEuropa - Полная аналитика сайта
echo "=== VIVAEUROPA SITE AUDIT ==="

# Конфигурация ожидаемых контактов
EXPECTED_TG="https://t.me/vivaeurop"
EXPECTED_WA_NUM="79291735720"
EXPECTED_EMAIL="vivaeuropa.sup@gmail.com"

# Создаем временные файлы для сбора данных
CONTACTS_CSV="audit_contacts.csv"
TEMP_CONTACTS="/tmp/contacts_temp.txt"
TEMP_ISSUES="/tmp/issues_temp.txt"

echo "file,selector_or_text,type,href,has_target_blank,has_rel_noopener" > "$CONTACTS_CSV"

echo "=== 1. СКАНИРОВАНИЕ КОНТАКТНЫХ ССЫЛОК ==="

# Сканируем все HTML файлы на контактные ссылки
for file in *.html; do
    if [[ -f "$file" ]]; then
        echo "Сканируем $file..."
        
        # WhatsApp ссылки
        grep -n "wa\.me" "$file" | while IFS=':' read -r line_num line_content; do
            href=$(echo "$line_content" | grep -o 'href="[^"]*"' | sed 's/href="//;s/"//')
            has_target=$(echo "$line_content" | grep -q 'target="_blank"' && echo "true" || echo "false")
            has_rel=$(echo "$line_content" | grep -q 'rel="noopener"' && echo "true" || echo "false")
            echo "$file,line_$line_num,wa,$href,$has_target,$has_rel" >> "$CONTACTS_CSV"
        done
        
        # Telegram ссылки
        grep -n "t\.me" "$file" | while IFS=':' read -r line_num line_content; do
            href=$(echo "$line_content" | grep -o 'href="[^"]*"' | sed 's/href="//;s/"//')
            has_target=$(echo "$line_content" | grep -q 'target="_blank"' && echo "true" || echo "false")
            has_rel=$(echo "$line_content" | grep -q 'rel="noopener"' && echo "true" || echo "false")
            echo "$file,line_$line_num,tg,$href,$has_target,$has_rel" >> "$CONTACTS_CSV"
        done
        
        # Email ссылки
        grep -n "mailto:" "$file" | while IFS=':' read -r line_num line_content; do
            href=$(echo "$line_content" | grep -o 'href="[^"]*"' | sed 's/href="//;s/"//')
            has_target=$(echo "$line_content" | grep -q 'target="_blank"' && echo "true" || echo "false")
            has_rel=$(echo "$line_content" | grep -q 'rel="noopener"' && echo "true" || echo "false")
            echo "$file,line_$line_num,mail,$href,$has_target,$has_rel" >> "$CONTACTS_CSV"
        done
    fi
done

echo "=== 2. ПРОВЕРКА ЗАПРЕЩЕННЫХ ТЕМ ==="

# Запрещенные темы
FORBIDDEN_PATTERNS=(
    "срок|длительност|недел|день|час|месяц|в течени|быстр"
    "собесед|interview"
    "\\bNIE\\b"
    "банк|bank"
    "(англи|испанск).{0,60}(язык|консульта|общени)|язык.{0,60}(англи|испанск)"
    "калькулят"
    "Малаг|Malag"
)

for file in *.html; do
    if [[ -f "$file" ]]; then
        for pattern in "${FORBIDDEN_PATTERNS[@]}"; do
            grep -ni "$pattern" "$file" | head -5 | while IFS=':' read -r line_num line_content; do
                echo "FORBIDDEN: $file:$line_num: $(echo "$line_content" | cut -c1-80)..." >> "$TEMP_ISSUES"
            done
        done
    fi
done

echo "=== 3. ПРОВЕРКА ВАЛЮТЫ ==="

# Поиск $ и USD
for file in *.html; do
    if [[ -f "$file" ]]; then
        grep -n '\$\|USD' "$file" | while IFS=':' read -r line_num line_content; do
            echo "CURRENCY_USD: $file:$line_num: $(echo "$line_content" | cut -c1-80)..." >> "$TEMP_ISSUES"
        done
        
        # Евро перед числом (€400 вместо 400 €)
        grep -n '€[0-9]' "$file" | while IFS=':' read -r line_num line_content; do
            echo "EURO_BEFORE: $file:$line_num: $(echo "$line_content" | cut -c1-80)..." >> "$TEMP_ISSUES"
        done
    fi
done

echo "=== 4. ПРОВЕРКА АРТЕФАКТОВ ==="

# Поиск буквального "nbsp;€"
grep -rn "nbsp;€" *.html >> "$TEMP_ISSUES" 2>/dev/null || true

# Поиск href="#" у контактных кнопок
grep -rn 'href="#".*\(whatsapp\|telegram\|email\|cta-btn\)' *.html >> "$TEMP_ISSUES" 2>/dev/null || true

# Поиск квадратных символов
grep -rn "□" *.html *.css >> "$TEMP_ISSUES" 2>/dev/null || true

echo "=== 5. ПРОВЕРКА HERO СЕКЦИЙ ==="

# Проверяем RU страницы на hero и data-page
for page in "index_ru:home" "process_ru:process" "about_ru:about"; do
    IFS=':' read -r file expected_page <<< "$page"
    file_html="${file}.html"
    
    if [[ -f "$file_html" ]]; then
        # Проверяем data-page
        if ! grep -q "data-page=\"$expected_page\"" "$file_html"; then
            echo "HERO_ISSUE: $file_html: missing or incorrect data-page='$expected_page'" >> "$TEMP_ISSUES"
        fi
        
        # Проверяем наличие hero секции
        if ! grep -q 'class="hero"' "$file_html"; then
            echo "HERO_ISSUE: $file_html: missing .hero section" >> "$TEMP_ISSUES"
        fi
        
        # Проверяем preload для фона
        bg_file="bg_${expected_page}.webp"
        if ! grep -q "preload.*$bg_file" "$file_html"; then
            echo "HERO_ISSUE: $file_html: missing preload for $bg_file" >> "$TEMP_ISSUES"
        fi
    else
        echo "HERO_ISSUE: $file_html: file not found" >> "$TEMP_ISSUES"
    fi
done

echo "=== 6. ПРОВЕРКА ФОНОВЫХ ИЗОБРАЖЕНИЙ ==="

for bg in "bg_home.webp" "bg_process.webp" "bg_about.webp"; do
    if [[ ! -f "$bg" ]]; then
        echo "MISSING_BG: $bg not found" >> "$TEMP_ISSUES"
    fi
done

echo "=== 7. ПРОВЕРКА JS ЛОВУШЕК ==="

if [[ -f "app.js" ]]; then
    # Ищем preventDefault в обработчиках контактов
    grep -n "preventDefault\|return false" app.js | while IFS=':' read -r line_num line_content; do
        echo "JS_TRAP: app.js:$line_num: $(echo "$line_content" | cut -c1-80)..." >> "$TEMP_ISSUES"
    done
    
    # Ищем старые константы
    grep -n "wa\.me\|t\.me\|mailto:" app.js | while IFS=':' read -r line_num line_content; do
        if ! echo "$line_content" | grep -q "$EXPECTED_TG\|$EXPECTED_WA_NUM\|$EXPECTED_EMAIL"; then
            echo "JS_OLD_CONST: app.js:$line_num: $(echo "$line_content" | cut -c1-80)..." >> "$TEMP_ISSUES"
        fi
    done
fi

echo "=== 8. ПРОВЕРКА ОСТАТКОВ PRICING ==="

# Ищем файлы pricing
ls pricing_*.html 2>/dev/null | while read -r file; do
    echo "PRICING_FILE: $file still exists" >> "$TEMP_ISSUES"
done

# Ищем ссылки на pricing в HTML
grep -rn -i "pricing\|цены" *.html | grep -i "href\|link" | while IFS=':' read -r file line_num line_content; do
    echo "PRICING_LINK: $file:$line_num: $(echo "$line_content" | cut -c1-80)..." >> "$TEMP_ISSUES"
done

echo "=== 9. ПРОВЕРКА ДУБЛЕЙ КОНТАКТОВ ==="

for file in *.html; do
    if [[ -f "$file" ]]; then
        contact_blocks=$(grep -c "contact-actions\|contact-cta" "$file" 2>/dev/null || echo "0")
        if [[ $contact_blocks -gt 1 ]]; then
            echo "CONTACT_DUPES: $file: $contact_blocks contact blocks found" >> "$TEMP_ISSUES"
        fi
    fi
done

echo "Аудит завершен. Данные собраны в $CONTACTS_CSV и $TEMP_ISSUES"
