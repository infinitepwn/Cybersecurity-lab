# Lab 5 防火墙实验报告

本项目沿用前几次实验报告的 XeLaTeX 版式、封面和模块化结构。实验一正文及其关键证据已整理；实验二、整体实验分工、总结讨论和完成时间仍留待后续填写。

在本目录执行 `make` 编译。过程文件位于 `build/`，PDF 位于 `dist/report.pdf`；`make clean` 清理过程文件，`make distclean` 同时清理 PDF。需要本机可用的 GNU Make、XeLaTeX、latexmk 以及 `mkdir`、`cp`、`rm` 命令，与前几次报告相同。

实验一完整 Netfilter 源码和构建文件保存在 `code/netfilter.c`、`code/Makefile` 中；附录直接引用这两份文件，便于报告与代码一并提交。实验截图位于 `figures/task1/`。实验环境和运行说明见工作区的 `Experiment5/task1/`。

| 文件 | 内容 |
|---|---|
| `report.tex` | 封面信息与报告章节顺序 |
| `content/task1.tex` | 实验一环境、实现、过程、结果与分析 |
| `content/task1/1target.tex` | 实验一目的 |
| `content/task1/2principle.tex` | 实验一原理 |
| `content/append/key-code.tex` | 完整源码附录 |
| `code/netfilter.c`、`code/Makefile` | 可单独提交的实验源代码 |
| `figures/task1/` | 实验一过程和结果截图 |
| `content/task2.tex` | 实验二占位章节 |
| `content/discussion.tex` | 整体总结与讨论占位章节 |
