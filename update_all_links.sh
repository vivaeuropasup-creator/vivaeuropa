#!/bin/bash

# VivaEuropa - Обновление всех ссылок контактов согласно техзаданию
echo "=== ОБНОВЛЕНИЕ ВСЕХ ССЫЛОК КОНТАКТОВ ==="

# Создаем лог файл
LOG_FILE="_cursor_task_log.txt"
echo "VivaEuropa - Contact Links Update Log" > "$LOG_FILE"
echo "Started: $(date)" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Правильные ссылки согласно техзаданию
WA_LINK='https://wa.me/79291735720?text=%D0%97%D0%B4%D1%80%D0%B0%D0%B2%D1%81%D1%82%D0%B2%D1%83%D0%B9%D1%82%D0%B5%2C%20%D1%85%D0%BE%D1%87%D1%83%20%D0%BF%D0%BE%D0%BB%D1%83%D1%87%D0%B8%D1%82%D1%8C%20%D0%92%D0%9D%D0%96%20%D0%B2%20%D0%98%D1%81%D0%BF%D0%B0%D0%BD%D0%B8%D0%B8'
TG_LINK='https://t.me/vivaeurop'
EMAIL_LINK='mailto:vivaeuropa.sup@gmail.com?subject=%D0%97%D0%B0%D0%BF%D1%80%D0%BE%D1%81%20%D0%BF%D0%BE%20%D0%92%D0%9D%D0%96%20%D0%98%D1%81%D0%BF%D0%B0%D0%BD%D0%B8%D0%B8&body=%D0%98%D0%BC%D1%8F%3A%0A%D0%A1%D0%BF%D0%BE%D1%81%D0%BE%D0%B1%20%D1%81%D0%B2%D1%8F%D0%B7%D0%B8%3A%0A%D0%93%D0%BE%D1%80%D0%BE%D0%B4%2F%D1%81%D1%82%D1%80%D0%B0%D0%BD%D0%B0%3A%0A%D0%9A%D0%BE%D1%80%D0%BE%D1%82%D0%BA%D0%BE%20%D1%81%D1%83%D1%82%D1%8C%3A%0A'

for file in *.html; do
    if [[ -f "$file" ]]; then
        echo "Обрабатываем $file..."
        
        wa_count=0
        tg_count=0
        mail_count=0
        
        # Создаем временный файл
        temp_file=$(mktemp)
        
        # Обновляем WhatsApp ссылки
        if grep -q "wa\.me\|WhatsApp\|whatsapp" "$file"; then
            # Заменяем все WhatsApp ссылки на правильную
            sed "s|href=['\"]https://wa\.me/[^'\"]*['\"]|href=\"$WA_LINK\"|g" "$file" > "$temp_file"
            cp "$temp_file" "$file"
            
            # Добавляем target и rel если их нет
            sed -i '' 's|href="https://wa\.me/[^"]*" class="cta-btn whatsapp"|href="'$WA_LINK'" class="cta-btn whatsapp" target="_blank" rel="noopener"|g' "$file"
            
            wa_count=$(grep -c "wa\.me" "$file" || echo "0")
        fi
        
        # Обновляем Telegram ссылки
        if grep -q "t\.me\|Telegram\|telegram" "$file"; then
            # Заменяем все Telegram ссылки на правильную
            sed -i '' "s|href=['\"]https://t\.me/[^'\"]*['\"]|href=\"$TG_LINK\"|g" "$file"
            
            # Добавляем target и rel если их нет
            sed -i '' 's|href="https://t\.me/[^"]*" class="cta-btn telegram"|href="'$TG_LINK'" class="cta-btn telegram" target="_blank" rel="noopener"|g' "$file"
            
            tg_count=$(grep -c "t\.me" "$file" || echo "0")
        fi
        
        # Обновляем Email ссылки
        if grep -q "mailto:\|Email\|email" "$file"; then
            # Заменяем все email ссылки на правильную
            sed -i '' "s|href=['\"]mailto:[^'\"]*['\"]|href=\"$EMAIL_LINK\"|g" "$file"
            
            mail_count=$(grep -c "mailto:" "$file" || echo "0")
        fi
        
        # Санитарная чистка
        # Удаляем href="#" для кнопок контактов
        sed -i '' 's|href="#" class="cta-btn whatsapp"|href="'$WA_LINK'" class="cta-btn whatsapp" target="_blank" rel="noopener"|g' "$file"
        sed -i '' 's|href="#" class="cta-btn telegram"|href="'$TG_LINK'" class="cta-btn telegram" target="_blank" rel="noopener"|g' "$file"
        sed -i '' 's|href="#" class="cta-btn email"|href="'$EMAIL_LINK'" class="cta-btn email"|g' "$file"
        
        # Добавляем target="_blank" rel="noopener" ко всем внешним ссылкам если их нет
        sed -i '' 's|href="https://wa\.me/[^"]*"|href="'$WA_LINK'" target="_blank" rel="noopener"|g' "$file"
        sed -i '' 's|href="https://t\.me/[^"]*"|href="'$TG_LINK'" target="_blank" rel="noopener"|g' "$file"
        
        # Логируем результат
        if [[ $wa_count -gt 0 || $tg_count -gt 0 || $mail_count -gt 0 ]]; then
            echo "DONE links: $file (wa:$wa_count|tg:$tg_count|mail:$mail_count)" >> "$LOG_FILE"
        fi
        
        rm -f "$temp_file"
        echo "✓ $file обновлен (WA:$wa_count, TG:$tg_count, Email:$mail_count)"
    fi
done

echo "" >> "$LOG_FILE"
echo "Completed: $(date)" >> "$LOG_FILE"

echo "=== ОБНОВЛЕНИЕ ЗАВЕРШЕНО ==="
echo "Лог сохранен в $LOG_FILE"
