clear all
set more off
capture log close
log using "replication_log.txt", text replace


* 1. 数据加载与面板设置
use "C:\Users\Josephine\Desktop\ai\数据.dta", clear

xtset id year
describe
summarize

* 2. 基准回归复现
reghdfe manup robot_exp, absorb(year id) vce(cluster id)
est store m11

reghdfe manup robot_exp rdm, absorb(year id) vce(cluster id)
est store m12

reghdfe manup robot_exp rdm hum, absorb(year id) vce(cluster id)
est store m13

reghdfe manup robot_exp rdm hum mark, absorb(year id) vce(cluster id)
est store m14

reghdfe manup robot_exp rdm hum mark trans, absorb(year id) vce(cluster id)
est store m15

reghdfe manup robot_exp rdm hum mark trans df, absorb(year id) vce(cluster id)
est store m16

reghdfe manup robot_exp rdm hum mark trans df fdi, absorb(year id) vce(cluster id)
est store m17

* 输出基准回归结果
capture erase "基准回归_修改后.rtf"
capture erase "基准回归_修改后.txt"

esttab m11 m12 m13 m14 m15 m16 m17 using "基准回归_修改后.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表1：基准回归分析（修改后）") ///
    mtitle("(1)" "(2)" "(3)" "(4)" "(5)" "(6)" "(7)")

esttab m11 m12 m13 m14 m15 m16 m17 using "基准回归_修改后.txt", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表1：基准回归分析（修改后）") ///
    mtitle("(1)" "(2)" "(3)" "(4)" "(5)" "(6)" "(7)") ///
    plain

esttab m11 m12 m13 m14 m15 m16 m17, ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表1：基准回归分析（修改后）")


* 3. 稳健性检验
* 3.1 人工智能的再度量
capture drop robot_exp1_log
gen robot_exp1_log = log(1 + robot_exp1)

reghdfe manup robot_exp1_log rdm hum mark trans df fdi, absorb(year id) vce(cluster id)
est store m21

* 3.2 制造业升级的再度量
reghdfe manup1 robot_exp rdm hum mark trans df fdi, absorb(year id) vce(cluster id)
est store m22

* 3.3 剔除部分城市
drop if se== 1
. reghdfe manup robot_exp rdm hum mark trans df fdi, absorb(year id) vce(r)
. est store m23 

* 3.4 工具变量法
ivreg2 manup (robot_exp = robot_expA) rdm hum mark trans df fdi i.year i.id, ///
    cluster(id) first
est store m25

est store m24

* 输出稳健性检验结果
capture erase "稳健性检验_修改后.rtf"
capture erase "稳健性检验_修改后.txt"

esttab m21 m22 m23 m24 m25 using "稳健性检验_修改后.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表2：稳健性检验（修改后）")

esttab m21 m22 m23 m24 m25 using "稳健性检验_修改后.txt", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表2：稳健性检验（修改后）") ///
    plain
	
esttab m21 m22 m23 m24 m25, ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表2：稳健性检验（修改后）")

* 4. 异质性分析
use "C:\Users\Josephine\Desktop\ai\数据.dta", clear
xtset id year

* 4.1 数字经济发展水平
reghdfe manup robot_exp rdm hum mark trans df fdi if digital_level == 0, absorb(year id) vce(cluster id)
est store m31

reghdfe manup robot_exp rdm hum mark trans df fdi if digital_level == 1, absorb(year id) vce(cluster id)
est store m32

* 4.2 中心外围城市
reghdfe manup robot_exp rdm hum mark trans df fdi if ct == 0, absorb(year id) vce(cluster id)
est store m33

reghdfe manup robot_exp rdm hum mark trans df fdi if ct == 1, absorb(year id) vce(cluster id)
est store m34

* 4.3 产业周期异质性
reghdfe manup robot_exp rdm hum mark trans df fdi if cycle == 0, absorb(year id) vce(cluster id)
est store m35

reghdfe manup robot_exp rdm hum mark trans df fdi if cycle == 1, absorb(year id) vce(cluster id)
est store m36

* 输出异质性分析结果
capture erase "异质性_数字经济.rtf"
capture erase "异质性_数字经济.txt"
capture erase "异质性_城市类型.rtf"
capture erase "异质性_城市类型.txt"
capture erase "异质性_产业周期.rtf"
capture erase "异质性_产业周期.txt"

esttab m31 m32 using "异质性_数字经济.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("数字经济发展水平异质性")

esttab m33 m34 using "异质性_城市类型.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("中心外围城市异质性")

esttab m35 m36 using "异质性_产业周期.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("产业周期异质性")

esttab m31 m32 using "异质性_数字经济.txt", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("数字经济发展水平异质性") ///
    plain

esttab m31 m32 m33 m34 m35 m36, ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("异质性分析汇总")

* 5. 作用机制检验
* 5.1 劳动力集聚机制（原文两步法）
reghdfe agg robot_exp rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m41

reghdfe manup agg robot_exp rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m42

* 5.2 创新能力机制
reghdfe tec robot_exp rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m43

reghdfe manup tec robot_exp rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m44

* 5.3 资源配置机制
reghdfe res robot_exp rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m45

reghdfe manup res robot_exp rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m46

* 输出机制检验结果
capture erase "机制检验_修改后.rtf"
capture erase "机制检验_修改后.txt"

esttab m41 m42 m43 m44 m45 m46 using "机制检验_修改后.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表4：机制检验（修改后）")
	
esttab m41 m42 m43 m44 m45 m46 using "机制检验_修改后.txt", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表4：机制检验（修改后）") ///
    plain

esttab m41 m42 m43 m44 m45 m46, ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表4：机制检验（修改后）")


* 6. 调节效应分析
* 先删除可能已存在的中心化变量，避免重复定义错误
capture drop mean_* c_* *_lag* *_center

* 对变量进行中心化处理
foreach var in robot_exp ptf efe stf bce {
    * 检查变量是否存在
    capture confirm variable `var'
    if _rc == 0 {
        * 检查是否已存在中心化变量，如果存在则先删除
        capture drop mean_`var' c_`var'
        
        * 计算组内均值并中心化
        egen mean_`var' = mean(`var'), by(id)
        gen k_`var' = `var' - mean_`var'
        di "已对变量 `var' 进行中心化处理"
    }
    else {
        di "警告：变量 `var' 不存在，跳过中心化"
    }
}

* 6.1 企业挖潜改造资金（滞后1期）
capture drop ptf1_lag1
gen ptf1_lag1 = k_robot_exp * L1.k_ptf
reghdfe L1.manup ptf1_lag1 k_robot_exp L1.k_ptf rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m51

* 6.2 教育支出（滞后1期）
capture drop efe1_lag1
gen efe1_lag1 = k_robot_exp * L1.k_efe
reghdfe L1.manup efe1_lag1 k_robot_exp L1.k_efe rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m52

* 6.3 科技三项费用（滞后1期）
capture drop stf1_lag1
gen stf1_lag1 = k_robot_exp * L1.k_stf
reghdfe L1.manup stf1_lag1 k_robot_exp L1.k_stf rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m53

* 6.4 基本建设支出（滞后1期）
capture drop bce1_lag1
gen bce1_lag1 = k_robot_exp * L1.k_bce
reghdfe L1.manup bce1_lag1 k_robot_exp L1.k_bce rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store m54

* 输出调节效应结果
capture erase "调节效应_修改后.rtf"
capture erase "调节效应_修改后.txt"

esttab m51 m52 m53 m54 using "调节效应_修改后.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表5：财政支出调节效应（修改后）")
	
esttab m51 m52 m53 m54 using "调节效应_修改后.txt", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表5：财政支出调节效应（修改后）") ///
    plain

esttab m51 m52 m53 m54, ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表5：财政支出调节效应（修改后）")

* 7. 运行原文代码作为对比

* 为了对比，运行一次原文的基准回归（使用稳健标准误）
use "C:\Users\Josephine\Desktop\ai\数据.dta", clear
xtset id year

reghdfe manup robot_exp, absorb(year id) vce(r)
matrix b_original = e(b)
matrix se_original = e(V)

* 运行修改后的基准回归
reghdfe manup robot_exp, absorb(year id) vce(cluster id)
matrix b_modified = e(b)
matrix se_modified = e(V)

* 创建差异对比表格
clear
set obs 1
gen variable = "robot_exp"
gen coef_original = b_original[1,1]
gen se_original = sqrt(se_original[1,1])
gen coef_modified = b_modified[1,1]
gen se_modified = sqrt(se_modified[1,1])
gen diff_coef = coef_modified - coef_original
gen diff_se = se_modified - se_original
gen tstat_original = coef_original / se_original
gen tstat_modified = coef_modified / se_modified

list variable coef_original se_original coef_modified se_modified diff_coef diff_se, clean noobs

* 输出差异对比结果到文件
capture erase "差异对比.txt"
file open diff using "差异对比.txt", write replace
file write diff "变量名,原文系数,原文标准误,复现系数,复现标准误,系数差异,标准误差异" _n
file write diff "robot_exp," ///
    (coef_original) "," (se_original) "," ///
    (coef_modified) "," (se_modified) "," ///
    (diff_coef) "," (diff_se)
file close diff

capture erase "所有估计结果.ster"
estimates save "所有估计结果.ster", replace

log close

* 清理临时变量
capture drop *_lag* mean_* c_* high_gdp robot_exp1_log


* 扩展分析：动态效应分析
* 研究问题：AI对制造业升级的影响是否存在时滞效应？
* 方法：构建AI变量的滞后项，检验不同滞后期的效应

use "C:\Users\Josephine\Desktop\ai\数据.dta", clear
xtset id year

* 正确创建滞后变量（先排序）
sort id year

* 逐个创建滞后变量
gen robot_exp_lag1 = L.robot_exp
gen robot_exp_lag2 = L2.robot_exp  
gen robot_exp_lag3 = L3.robot_exp
gen robot_exp_lag4 = L4.robot_exp


* 检查滞后变量生成情况
sum robot_exp robot_exp_lag1 robot_exp_lag2 robot_exp_lag3 robot_exp_lag4

* 动态效应回归（使用新变量名）
reghdfe manup robot_exp robot_exp_lag1 robot_exp_lag2 robot_exp_lag3 robot_exp_lag4 ///
    rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store dynamic1

* 查看各期效应的显著性
di "=== 动态效应分析 ==="
di "当期效应系数: " _b[robot_exp]
di "滞后1期系数: " _b[robot_exp_lag1] " (t值: " _b[robot_exp_lag1]/_se[robot_exp_lag1] ")"
di "滞后2期系数: " _b[robot_exp_lag2] " (t值: " _b[robot_exp_lag2]/_se[robot_exp_lag2] ")"
di "滞后3期系数: " _b[robot_exp_lag3] " (t值: " _b[robot_exp_lag3]/_se[robot_exp_lag3] ")"
di "滞后4期系数: " _b[robot_exp_lag4] " (t值: " _b[robot_exp_lag4]/_se[robot_exp_lag4] ")"

* 计算累积效应
egen robot_exp_cum = rowtotal(robot_exp robot_exp_lag1 robot_exp_lag2 robot_exp_lag3 robot_exp_lag4)
replace robot_exp_cum = . if missing(robot_exp)  // 如果有缺失值

reghdfe manup robot_exp_cum rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store dynamic2

* 计算累积效应大小
scalar cum_effect = _b[robot_exp_cum]
di "5期累积效应系数: " cum_effect
di "解释：AI渗透度累计增加1单位，制造业升级提高" cum_effect*100 "%"

* 检验动态效应的稳定性（逐步加入滞后项）
reghdfe manup robot_exp robot_exp_lag1 rdm hum mark trans df fdi, ///
    absorb(id year) vce(cluster id)
est store dynamic1a

reghdfe manup robot_exp robot_exp_lag1 robot_exp_lag2 rdm hum mark trans df fdi, ///
    absorb(id year) vce(cluster id)
est store dynamic1b

reghdfe manup robot_exp robot_exp_lag1 robot_exp_lag2 robot_exp_lag3 ///
    rdm hum mark trans df fdi, absorb(id year) vce(cluster id)
est store dynamic1c

* 输出结果到文件
capture erase "扩展1_动态效应.txt"
capture erase "扩展1_动态效应.rtf"

esttab dynamic1a dynamic1b dynamic1c dynamic1 dynamic2 using "扩展1_动态效应.txt", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("扩展分析1：AI影响的动态效应") ///
    mtitle("滞后1期" "滞后2期" "滞后3期" "滞后4期" "累积效应")

esttab dynamic1a dynamic1b dynamic1c dynamic1 dynamic2, ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表：AI对制造业升级的动态效应")
	
esttab dynamic1a dynamic1b dynamic1c dynamic1 dynamic2 using "扩展1_动态效应.rtf", ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("扩展分析1：AI影响的动态效应") ///
    mtitle("滞后1期" "滞后2期" "滞后3期" "滞后4期" "累积效应")

esttab dynamic1a dynamic1b dynamic1c dynamic1 dynamic2, ///
    compress nogap r2 ar2 b(%9.3f) se(%9.3f) ///
    star(* 0.1 ** 0.05 *** 0.01) ///
    title("表：AI对制造业升级的动态效应")


* 计算效应衰减速度（如果滞后系数递减）
if !missing(_b[robot_exp_lag1]) & !missing(_b[robot_exp_lag2]) {
    scalar decay_rate12 = abs(_b[robot_exp_lag2] / _b[robot_exp_lag1])
    di "从滞后1期到2期的衰减率: " decay_rate12*100 "%"
}

if !missing(_b[robot_exp_lag2]) & !missing(_b[robot_exp_lag3]) {
    scalar decay_rate23 = abs(_b[robot_exp_lag3] / _b[robot_exp_lag2])
    di "从滞后2期到3期的衰减率: " decay_rate23*100 "%"
}

* 检验长期效应是否显著
test robot_exp_lag1 + robot_exp_lag2 + robot_exp_lag3 = 0
di "长期效应检验的F统计量: " r(F) " (p值: " r(p) ")"
