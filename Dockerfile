# ════════════════════════════════════════════════════════════════
# 🚀 VIRAL EMPIRE - NORTHFLANK EDITION (معدّل)
# ════════════════════════════════════════════════════════════════

# الأفضل: استخدام الصورة الرسمية لـ n8n كأساس
FROM docker.n8n.io/n8nio/n8n:latest

# ════════════════════════════════════════════════════════════════
# 📦 تثبيت أدوات الفيديو (كمدير)
# ════════════════════════════════════════════════════════════════
USER root

# تحديث وتثبيت الحزم الأساسية
RUN apt-get update && apt-get install -y --no-install-recommends \
    # FFmpeg ومعالجاته
    ffmpeg \
    libgl1-mesa-glx \
    libglib2.0-0 \
    # Python لـ yt-dlp
    python3 \
    python3-pip \
    # أدوات مساعدة
    curl \
    wget \
    && rm -rf /var/lib/apt/lists/*

# تثبيت yt-dlp (أحدث إصدار)
RUN pip3 install --break-system-packages --no-cache-dir \
    yt-dlp \
    && yt-dlp --version

# ════════════════════════════════════════════════════════════════
# ⚙️ إعدادات Northflank المطلوبة
# ════════════════════════════════════════════════════════════════
# منفذ Northflank الافتراضي (مهم جداً!)
ENV N8N_PORT=8080
ENV N8N_HOST=0.0.0.0
EXPOSE 8080

# المنطقة الزمنية
ENV TZ=Asia/Riyadh
ENV GENERIC_TIMEZONE=Asia/Riyadh
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# ════════════════════════════════════════════════════════════════
# 🔧 إعدادات n8n المتقدمة (لكوداتك المعقدة)
# ════════════════════════════════════════════════════════════════
ENV N8N_BLOCK_ENV_ACCESS_IN_NODE=false
ENV NODE_FUNCTION_ALLOW_BUILTIN=*
ENV NODE_FUNCTION_ALLOW_EXTERNAL=*
ENV EXECUTIONS_PROCESS=main
ENV NODE_OPTIONS="--max-old-space-size=2048"

# ════════════════════════════════════════════════════════════════
# 📁 إعداد مجلدات العمل
# ════════════════════════════════════════════════════════════════
RUN mkdir -p /tmp/videos && chmod 1777 /tmp \
    && mkdir -p /home/node/.n8n

# ════════════════════════════════════════════════════════════════
# 📝 سكربت البدء (مبسط وفعال)
# ════════════════════════════════════════════════════════════════
COPY <<EOF /home/node/start.sh
#!/bin/bash
echo ""
echo "🚀 VIRAL EMPIRE - Northflank Ready"
echo "📦 الأدوات المثبتة:"
echo "  • n8n: \$(n8n --version 2>/dev/null || echo 'جاهز')"
echo "  • FFmpeg: \$(ffmpeg -version 2>&1 | head -1 | awk '{print \$3}')"
echo "  • yt-dlp: \$(yt-dlp --version)"
echo "  • Python: \$(python3 --version)"
echo ""
echo "🌍 المنطقة: \$TZ | 🔌 المنفذ: \$N8N_PORT"
echo "⏳ جاري التشغيل..."
exec n8n start
EOF

RUN chmod +x /home/node/start.sh

# ════════════════════════════════════════════════════════════════
# 🔄 العودة لمستخدم n8n العادي
# ════════════════════════════════════════════════════════════════
USER node
WORKDIR /home/node

# ════════════════════════════════════════════════════════════════
# 🏁 الأمر النهائي
# ════════════════════════════════════════════════════════════════
CMD ["bash", "/home/node/start.sh"]
