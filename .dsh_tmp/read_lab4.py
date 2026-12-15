import re, sys

p = r'C:\Users\马思雯\.workbuddy\projects\c-日志收集与分析-LogCollectionAndAnalysis\77bc0936-cbaa-4e90-8828-d65dde25aca5\tool-results\chatcmpl-tool-9c1362efc54e8249-e6aba64d.txt'
s = open(p, encoding='utf-8').read()
a = int(sys.argv[1])
b = int(sys.argv[2])
seg = s[a:b]
seg = seg.replace('```', '\n```\n')
seg = re.sub(r'(#{2,3} )', r'\n\1', seg)
seg = re.sub(r'(> \*)', r'\n\1', seg)
print(seg)
