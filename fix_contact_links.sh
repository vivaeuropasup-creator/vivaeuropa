#!/bin/bash

# VivaEuropa - Исправление всех контактных ссылок
echo "=== ИСПРАВЛЕНИЕ КОНТАКТНЫХ ССЫЛОК ==="

LOG_FILE="_cursor_task_log.txt"

# Правильные ссылки из техзадания
WA_LINK='https://wa.me/79291735720?text=%D0%97%D0%B4%D1%80%D0%B0%D0%B2%D1%81%D1%82%D0%B2%D1%83%D0%B9%D1%82%D0%B5%2C%20%D1%85%D0%BE%D1%87%D1%83%20%D0%BF%D0%BE%D0%BB%D1%83%D1%87%D0%B8%D1%82%D1%8C%20%D0%92%D0%9D%D0%96%20%D0%B2%20%D0%98%D1%81%D0%BF%D0%B0%D0%BD%D0%B8%D0%B8'
TG_LINK='https://t.me/vivaeurop'
EMAIL_LINK='mailto:vivaeuropa.sup@gmail.com?subject=%D0%97%D0%B0%D0%BF%D1%80%D0%BE%D1%81%20%D0%BF%D0%BE%20%D0%92%D0%9D%D0%96%20%D0%98%D1%81%D0%BF%D0%B0%D0%BD%D0%B8%D0%B8&body=%D0%98%D0%BC%D1%8F%3A%0A%D0%A1%D0%BF%D0%BE%D1%81%D0%BE%D0%B1%20%D1%81%D0%B2%D1%8F%D0%B7%D0%B8%3A%0A%D0%93%D0%BE%D1%80%D0%BE%D0%B4%2F%D1%81%D1%82%D1%80%D0%B0%D0%BD%D0%B0%3A%0A%D0%9A%D0%BE%D1%80%D0%BE%D1%82%D0%BA%D0%BE%20%D1%81%D1%83%D1%82%D1%8C%3A%0A'

for file in *.html; do
    if [[ -f "$file" ]]; then
        echo "Обрабатываем $file..."
        
        wa_count=0
        tg_count=0
        mail_count=0
        
        # Проверяем и исправляем WhatsApp ссылки
        if grep -q "wa\.me\|WhatsApp\|whatsapp" "$file"; then
            # Заменяем все WhatsApp ссылки на правильную
            sed -i '' "s|href=\"https://wa\.me/[^\"]*\"|href=\"$WA_LINK\"|g" "$file"
            # Убираем href="#" у WhatsApp кнопок
            sed -i '' "s|href=\"#\" class=\"cta-btn whatsapp\"|href=\"$WA_LINK\" class=\"cta-btn whatsapp\"|g" "$file"
            # Добавляем target="_blank" rel="noopener" если их нет
            sed -i '' "s|href=\"$WA_LINK\"|href=\"$WA_LINK\" target=\"_blank\" rel=\"noopener\"|g" "$file"
            # Убираем дубли атрибутов
            sed -i '' 's|target="_blank" rel="noopener" target="_blank" rel="noopener"|target="_blank" rel="noopener"|g' "$file"
            
            wa_count=$(grep -c "wa\.me/79291735720" "$file" 2>/dev/null || echo "0")
        fi
        
        # Проверяем и исправляем Telegram ссылки
        if grep -q "t\.me\|Telegram\|telegram" "$file"; then
            # Заменяем все Telegram ссылки на правильную
            sed -i '' "s|href=\"https://t\.me/[^\"]*\"|href=\"$TG_LINK\"|g" "$file"
            # Убираем href="#" у Telegram кнопок
            sed -i '' "s|href=\"#\" class=\"cta-btn telegram\"|href=\"$TG_LINK\" class=\"cta-btn telegram\"|g" "$file"
            # Добавляем target="_blank" rel="noopener" если их нет
            sed -i '' "s|href=\"$TG_LINK\"|href=\"$TG_LINK\" target=\"_blank\" rel=\"noopener\"|g" "$file"
            # Убираем дубли атрибутов
            sed -i '' 's|target="_blank" rel="noopener" target="_blank" rel="noopener"|target="_blank" rel="noopener"|g' "$file"
            
            tg_count=$(grep -c "t\.me/vivaeurop" "$file" 2>/dev/null || echo "0")
        fi
        
        # Email ссылки уже исправлены в предыдущем шаге, только подсчитаем
        if grep -q "mailto:" "$file"; then
            mail_count=$(grep -c "mailto:" "$file" 2>/dev/null || echo "0")
        fi
        
        # Логируем результат если есть изменения
        if [[ $wa_count -gt 0 || $tg_count -gt 0 || $mail_count -gt 0 ]]; then
            echo "DONE contacts href/attrs: $file (wa $wa_count, tg $tg_count, mail $mail_count)" >> "$LOG_FILE"
            echo "✓ $file: WA:$wa_count, TG:$tg_count, Email:$mail_count"
        fi
    fi
done

echo "=== КОНТАКТНЫЕ ССЫЛКИ ИСПРАВЛЕНЫ ==="
