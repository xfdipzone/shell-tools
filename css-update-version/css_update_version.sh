#!/bin/bash

set -o nounset
set -o errexit

# 更新 CSS 文件内引用文件的版本
# 如 background:url('images/test.jpg'); 更新为 background:url('images/test.jpg?20261130121212');
#
# Date:     2019-12-24
# Author:   fdipzone
# Ver:      1.0

css_template_path="/tmp/css_template"   # css template path
css_path="/tmp/css"                     # css path
replace_tags=(".png" ".jpg" ".gif")     # file type
convert_num=0                           # save convert num
search_child=0                          # search child 0: 不遍历子目录（默认） 1: 遍历子目录

# 显示帮助信息
function usage(){
    cat <<'EOF'
用法: $(basename "$0") [选项] [0|1]

说明:
  更新 CSS 文件内引用静态资源（.png / .jpg / .gif）的版本号时间戳。
  例如: background:url('images/test.jpg'); -> background:url('images/test.jpg?20261130121212');

选项:
  --help    显示此帮助信息并退出

位置参数:
  0         不遍历子目录（默认）
  1         遍历子目录

示例:
  $(basename "$0") --help
  $(basename "$0") 0
  $(basename "$0") 1
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case "$1" in
        --help)
            usage
            exit 0
            ;;
        0|1)
            search_child="$1"
            shift
            ;;
        *)
            echo "未知参数: $1" >&2
            echo "请使用 --help 查看帮助信息。" >&2
            exit 1
            ;;
    esac
done

# 创建新版本的 CSS 引用文件
function create(){
    template_file=$1
    dest_file=$2

    dest_folder=${dest_file%/*}

    if [ ! -d "$dest_folder" ]; then
        mkdir -p $dest_folder
    fi

    # 复制 template 到目标文件
    cp "$template_file" "$dest_file"

    for tag in ${replace_tags[*]} ; do
        new_tag="$tag?$(date +%Y%m%d%H%M%S)"

        # 使用sed -i 替换文件内容
        sed -i "s/$tag/$new_tag/g" "$dest_file"
    done

    convert_num=$(($convert_num+1))

    to_log "$template_file convert to $dest_file success"
}

# 记录日志
function to_log(){
    echo $1
}

# 更新 CSS 引用文件版本
function update(){
    if [ -d "$css_template_path" ] && [ -d "$css_path" ]; then

        if [ "$search_child" -eq 0 ]; then
            maxdepth=" -maxdepth 1 "
        else
            maxdepth=""
        fi

        for file in $(find $css_template_path $maxdepth -name "*.css" -type f) ; do
            dest_file=${file/$css_template_path/$css_path}
            create $file $dest_file
        done

        echo "convert num: $convert_num"

    else
        to_log "$css_template_path or $css_path not exists"
    fi
}

update

exit 0
