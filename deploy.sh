#!/bin/bash
# GitHub Pages 自动部署脚本
# 用法: ./deploy.sh YOUR_GITHUB_TOKEN

TOKEN=$1
REPO="gjyssg-ops/semidaily"

if [ -z "$TOKEN" ]; then
    echo "❌ 需要提供 GitHub Personal Access Token"
    echo "用法: ./deploy.sh YOUR_TOKEN"
    exit 1
fi

echo "🚀 正在部署到 GitHub Pages..."
echo "仓库: $REPO"

# 创建远程仓库（如果不存在）
curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user/repos \
  -d '{
    "name": "semidaily",
    "description": "半导体资本早报 - 每日A股半导体投融资动态",
    "private": false,
    "has_pages": true
  }' > /dev/null

echo "✅ 仓库已创建或已存在"

# 配置远程仓库
cd /tmp/semidaily-site
git remote remove origin 2>/dev/null || true
git remote add origin https://$TOKEN@github.com/$REPO.git

# 推送到GitHub
git push -u origin master --force

echo "✅ 代码已推送到 GitHub"

# 开启GitHub Pages
curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/repos/$REPO/pages \
  -d '{
    "source": {
      "branch": "master",
      "path": "/"
    }
  }' > /dev/null

echo "✅ GitHub Pages 已开启"
echo ""
echo "🎉 部署完成！"
echo "访问地址: https://gjyssg-ops.github.io/semidaily"
echo ""
echo "注意：首次部署可能需要1-2分钟生效"
