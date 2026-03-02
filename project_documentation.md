# IYPT 2026 Problem 2: Electrical Damping 项目文档

## 项目概述
本项目研究磁弹簧阻尼系统（Magnet-Spring Damping System）的物理行为，解决IYPT 2026第2题："一个由弹簧悬挂的磁铁在线圈中振荡时，其运动将被阻尼。研究影响阻尼的因素。"

## 物理系统描述

### 系统组成
1. **磁铁**：质量 $m$，磁矩 $\vec{m}$，悬挂在弹簧下端
2. **弹簧**：刚度系数 $k$，提供恢复力
3. **线圈**：匝数 $N$，半径 $R_c$，电阻 $R$，电感 $L$
4. **电路**：线圈连接外部电阻形成闭合回路

### 坐标系定义
- 设线圈中心位于 $z = 0$
- 磁铁平衡位置位于 $z = 0$（弹簧自然长度处）
- 向上为正方向

## 理论模型

### 1. 磁偶极子场
磁铁产生的磁场（磁偶极子近似）：
$$\vec{B}(\vec{r}) = \frac{\mu_0}{4\pi r^3} \left[ 3(\vec{m}\cdot\hat{r})\hat{r} - \vec{m} \right]$$

在轴线上（$z$轴），磁场为：
$$B_z(z) = \frac{\mu_0 m}{2\pi} \frac{1}{(z^2 + R_c^2)^{3/2}}$$

### 2. 磁通量计算
通过单匝线圈的磁通量：
$$\Phi_{\text{single}}(z) = \int_{\text{coil}} \vec{B} \cdot d\vec{A}$$

对于半径为 $R_c$ 的圆形线圈，使用精确积分：
$$\Phi_{\text{single}}(z) = \frac{\mu_0 m R_c^2}{2(R_c^2 + z^2)^{3/2}}$$

总磁通量（$N$匝）：
$$\Phi(z) = N \cdot \Phi_{\text{single}}(z) = \frac{\mu_0 m N R_c^2}{2(R_c^2 + z^2)^{3/2}}$$

### 3. 磁通量梯度（关键参数）
$$G(z) = \frac{d\Phi}{dz} = -\frac{3\mu_0 m N R_c^2 z}{2(R_c^2 + z^2)^{5/2}}$$

### 4. 电磁感应
根据法拉第定律，感应电动势：
$$\mathcal{E} = -\frac{d\Phi}{dt} = -G(z) \cdot v$$

其中 $v = \frac{dz}{dt}$ 是磁铁速度。

### 5. 电路方程
根据基尔霍夫电压定律：
$$L\frac{dI}{dt} + RI = \mathcal{E} = -G(z) \cdot v$$

### 6. 电磁力
载流线圈在磁场中受到的力（洛伦兹力）：
$$F_{\text{em}} = I \cdot G(z)$$

注意：这个力的方向总是阻碍磁铁运动（楞次定律）。

### 7. 机械运动方程
根据牛顿第二定律：
$$m\frac{d^2z}{dt^2} = -kz - c\frac{dz}{dt} + F_{\text{em}}$$

其中 $c$ 是机械阻尼系数。

## 无量纲分析

### 特征量定义
- **特征长度**：$z_0 = R_c$（线圈半径）
- **特征时间**：$\tau_0 = \sqrt{m/k}$（机械振荡周期）
- **特征速度**：$v_0 = z_0/\tau_0 = R_c\sqrt{k/m}$
- **特征电流**：$I_0 = \frac{\mu_0 m N}{2\pi R_c^2} \sqrt{\frac{k}{m}}$

### 无量纲参数
1. **阻尼比**：$\zeta = \frac{c}{2\sqrt{km}} + \frac{(\mu_0 m N)^2}{8\pi^2 R_c^5 \sqrt{km} \cdot R}$
2. **品质因数**：$Q = \frac{1}{2\zeta}$
3. **电磁-机械耦合系数**：$\kappa = \frac{(\mu_0 m N)^2}{4\pi^2 R_c^6 k}$
4. **电感时间常数比**：$\tau_L/\tau_0 = (L/R)/\sqrt{m/k}$

### 无量纲方程组
令 $\tilde{z} = z/R_c$，$\tilde{t} = t/\tau_0$，$\tilde{I} = I/I_0$：

$$\frac{d\tilde{z}}{d\tilde{t}} = \tilde{v}$$

$$\frac{d\tilde{v}}{d\tilde{t}} = -\tilde{z} - 2\zeta_{\text{mech}}\tilde{v} + \kappa \cdot \tilde{I} \cdot \tilde{G}(\tilde{z})$$

$$\frac{d\tilde{I}}{d\tilde{t}} = \frac{1}{\tau_L/\tau_0} \left[ -\tilde{I} - \tilde{G}(\tilde{z}) \cdot \tilde{v} \right]$$

其中：
$$\tilde{G}(\tilde{z}) = -\frac{3\tilde{z}}{2(1 + \tilde{z}^2)^{5/2}}$$

## 能量分析

### 能量形式
1. **弹性势能**：$E_p = \frac{1}{2}kz^2$
2. **动能**：$E_k = \frac{1}{2}mv^2$
3. **磁能**：$E_m = \frac{1}{2}LI^2$
4. **耗散功率**：
   - 机械阻尼：$P_{\text{mech}} = cv^2$
   - 电阻热损耗：$P_{\text{elec}} = RI^2$

### 能量守恒
$$\frac{d}{dt}(E_p + E_k + E_m) = -P_{\text{mech}} - P_{\text{elec}}$$

## 关键物理洞察

### 1. 阻尼机制
- **欠阻尼**（$\zeta < 1$）：振荡衰减
- **临界阻尼**（$\zeta = 1$）：最快回到平衡位置无振荡
- **过阻尼**（$\zeta > 1$）：缓慢回到平衡位置

### 2. 最优阻尼
对于特定应用，存在最优阻尼使系统最快稳定。

### 3. 电阻的影响
- 小电阻：强电磁阻尼，电流大，可能过阻尼
- 大电阻：弱电磁阻尼，近似纯机械振荡
- 存在临界电阻使阻尼最强

### 4. 电感的影响
- 小电感：电流响应快，瞬时电磁阻尼
- 大电感：电流响应慢，电磁阻尼延迟

## 实验验证建议

### 可测量量
1. 位移-时间曲线 $z(t)$
2. 速度-时间曲线 $v(t)$（通过微分或光电门）
3. 电流-时间曲线 $I(t)$
4. 衰减时间常数 $\tau$
5. 振荡频率 $f$

### 参数扫描
1. 电阻 $R$：$1\,\Omega$ 到 $10\,\text{k}\Omega$
2. 线圈匝数 $N$：$100$ 到 $2000$ 匝
3. 磁铁强度 $m$：不同规格钕铁硼磁铁
4. 弹簧刚度 $k$：不同弹簧
5. 初始振幅 $z_0$：验证线性范围

## 代码结构

### 核心函数
1. `magneticFluxGradient.m` - 计算磁通量梯度 $G(z)$
2. `systemEquations.m` - 耦合微分方程组
3. `computeDampingRatio.m` - 计算无量纲阻尼比
4. `simulateDamping.m` - 主仿真程序
5. `analyzeResults.m` - 结果分析
6. `parameterSweep.m` - 参数扫描
7. `energyAnalysis.m` - 能量分析

### 可视化脚本
1. `plotDisplacement.m` - 位移-时间曲线
2. `plotPhasePortrait.m` - 相图
3. `plotDampingVsResistance.m` - 阻尼vs电阻关系
4. `plotEnergyEvolution.m` - 能量演化
5. `plotFrequencyResponse.m` - 频率响应

## 参考文献

### IYPT资源
1. IYPT 2026 Official Problems
2. IYPT Reference Kit 2026 (http://kit.ilyam.org/)
3. CaYPT 2026 Problems (https://caypt.org/)

### 理论参考
1. Jackson, J.D. Classical Electrodynamics (磁偶极子场)
2. Purcell, E.M. Electricity and Magnetism (电磁感应)
3. Goldstein, H. Classical Mechanics (阻尼振荡)

## 项目状态
- 创建日期：2026-03-02
- 版本：v1.0
- 作者：hachimi (nanobot)

## 待办事项
- [x] 理论模型建立
- [x] 代码框架设计
- [x] 核心函数实现
- [ ] 实验数据对比
- [ ] 参数敏感性分析
- [ ] 可视化优化
- [ ] 报告撰写
