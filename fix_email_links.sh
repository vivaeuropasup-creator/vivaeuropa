#!/bin/bash

# VivaEuropa - Исправление всех email ссылок
echo "=== ИСПРАВЛЕНИЕ EMAIL ССЫЛОК ==="

LOG_FILE="_cursor_task_log.txt"

for file in *.html; do
    if [[ -f "$file" ]]; then
        # Подсчитываем количество mailto ссылок без target="_blank"
        count_before=$(grep -c 'href="mailto:' "$file" 2>/dev/null || echo "0")
        
        if [[ $count_before -gt 0 ]]; then
            echo "Обрабатываем $file..."
            
            # Добавляем target="_blank" rel="noopener" к mailto ссылкам, у которых их нет
            sed -i '' 's|href="mailto:\([^"]*\)"|href="mailto:\1" target="_blank" rel="noopener"|g' "$file"
            
            # Убираем дублированные атрибуты если они появились
            sed -i '' 's|target="_blank" rel="noopener" target="_blank" rel="noopener"|target="_blank" rel="noopener"|g' "$file"
            
            count_after=$(grep -c 'href="mailto:.*target="_blank"' "$file" 2>/dev/null || echo "0")
            
            if [[ $count_after -gt 0 ]]; then
                echo "DONE email target/rel: $file ($count_after обновлено)" >> "$LOG_FILE"
                echo "✓ $file: $count_after email ссылок обновлено"
            fi
        fi
    fi
done

echo "=== EMAIL ССЫЛКИ ИСПРАВЛЕНЫ ==="
