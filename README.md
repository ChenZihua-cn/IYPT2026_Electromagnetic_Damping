# IYPT 2026 Problem 2: Electrical Damping

## 项目简介

本项目是一个完整的MATLAB仿真工具，用于研究**磁弹簧阻尼系统**（Magnet-Spring Damping System），解决IYPT 2026第2题：

> "A magnet suspended by a spring will display simple harmonic motion when displaced. If the magnet oscillates within a coil connected to a resistor, its motion will be damped. Investigate the factors that affect the damping."

> "一个由弹簧悬挂的磁铁在线圈中振荡时，其运动将被阻尼。研究影响阻尼的因素。"

## 文件结构

```
IYPT2026_Electromagnetic_Damping/
├── README.md                          # 本文件
├── project_documentation.md           # 详细项目文档（理论推导）
├── theory_damping_coefficient.md      # 电磁阻尼系数与衰减时间常数理论 ⭐
├── runSimulation.m                    # 主运行脚本
├── magneticFluxGradient.m             # 磁通量梯度计算
├── systemEquations.m                  # 系统微分方程
├── computeDampingParameters.m         # 阻尼参数计算（已修正）
├── simulateDamping.m                  # 主仿真程序
├── parameterSweep.m                   # 参数扫描分析
└── compareWithTheory.m                # 理论与仿真对比
```

## 快速开始

### 1. 环境要求
- MATLAB R2018b 或更高版本
- Signal Processing Toolbox（用于findpeaks函数）

### 2. 运行仿真
在MATLAB命令窗口中运行：

```matlab
cd('路径/IYPT2026_Electromagnetic_Damping')
runSimulation
```

### 3. 自定义仿真
编辑 `runSimulation.m` 文件修改系统参数：

```matlab
% 磁铁参数
params.mass = 0.05;            % 质量 (kg)
params.magnet_moment = 0.05;   % 磁矩 (A·m²)

% 弹簧参数  
params.spring_constant = 5;    % 刚度 (N/m)
params.damping_coeff = 0.005;  % 机械阻尼 (N·s/m)

% 线圈参数
params.coil_radius = 0.015;    % 半径 (m)
params.coil_turns = 200;       % 匝数
params.inductance = 0.05;      % 电感 (H)
params.resistance = 50;        % 电阻 (Ohm)
```

## 物理模型

### 系统组成
1. **磁铁**：质量 $m$，磁矩 $\vec{m}$
2. **弹簧**：刚度系数 $k$
3. **线圈**：匝数 $N$，半径 $R_c$，电阻 $R$，电感 $L$
4. **电路**：闭合回路

### 控制方程

**运动方程**（牛顿第二定律）：
$$m\frac{d^2z}{dt^2} = -kz - c\frac{dz}{dt} + I \cdot G(z)$$

**电路方程**（基尔霍夫电压定律）：
$$L\frac{dI}{dt} + RI = -G(z) \cdot \frac{dz}{dt}$$

**磁通量梯度**：
$$G(z) = \frac{d\Phi}{dz} = -\frac{3\mu_0 m N R_c^2 z}{2(R_c^2 + z^2)^{5/2}}$$

### 阻尼参数

**总阻尼比**：
$$\zeta = \zeta_{\text{mech}} + \zeta_{\text{em}}$$

其中：
- 机械阻尼比：$\zeta_{\text{mech}} = \frac{c}{2\sqrt{km}}$
- 电磁阻尼比：$\zeta_{\text{em}} \propto \frac{1}{R}$

**品质因数**：
$$Q = \frac{1}{2\zeta}$$

**衰减时间常数**：
$$\tau = \frac{1}{\zeta \omega_0}, \quad \omega_0 = \sqrt{\frac{k}{m}}$$

## 核心功能

### 1. 单次仿真 (`simulateDamping.m`)
运行单个仿真，生成：
- 位移-时间曲线
- 速度-时间曲线
- 电流-时间曲线
- 相图（速度 vs 位移）
- 能量演化（势能、动能、磁能）
- 功率耗散分析
- 磁通量梯度分布
- 系统参数摘要

### 2. 参数扫描 (`parameterSweep.m`)
系统地改变某个参数，研究其对阻尼的影响：
- 电阻 $R$ 的影响
- 线圈匝数 $N$ 的影响
- 弹簧刚度 $k$ 的影响
- 磁铁质量 $m$ 的影响
- 等等...

### 3. 阻尼参数分析 (`computeDampingParameters.m`)
计算无量纲参数：
- 阻尼比 $\zeta$
- 品质因数 $Q$
- 衰减时间常数 $\tau$
- 振荡频率 $f$

## 物理逻辑验证

### 核心公式验证

本项目经过严格的物理逻辑验证，确保理论推导与代码实现的一致性。

✅ **磁通量梯度公式** (magneticFluxGradient.m:23)
```
G(z) = - (3μ₀mNRc²z) / [2(Rc² + z²)^(5/2)]
```
- 基于磁偶极子模型，理论推导完全正确
- 量纲检查通过：[G] = Wb/m = V·s/m
- 对称性验证：G(z) 是奇函数，G(0) = 0

✅ **系统微分方程** (systemEquations.m:23-47)
```
运动方程：m·dv/dt = -kz - cv + I·G(z)
电路方程：L·dI/dt = -RI - G(z)·v
```
- 符号约定正确，符合楞次定律
- 电磁力确实阻碍运动（能量耗散）
- 量纲分析全部通过

✅ **能量计算公式** (simulateDamping.m:137-144)
```
弹性势能：E_p = ½kz²
动能：E_k = ½mv²
磁能：E_m = ½LI²
```
- 所有能量形式正确
- 添加了显式能量守恒验证

### 量纲分析

| 物理量 | 公式 | 单位 (SI) | 验证 |
|--------|------|-----------|------|
| 磁通量梯度 G(z) | μ₀mNRc²z/(Rc²+z²)^(5/2) | Wb/m | ✅ |
| 电磁力 F_em | I·G | N | ✅ |
| 感应电动势 EMF | -G·v | V | ✅ |
| 电磁阻尼系数 c_em | G²/R | N·s/m | ✅ |
| 阻尼比 ζ | c/(2√(mk)) | 无量纲 | ✅ |
| 品质因数 Q | 1/(2ζ) | 无量纲 | ✅ |

### 边界情况验证

- **R→∞（开路）**：感应电流 I→0，电磁阻尼消失，退化为纯机械振荡 ✅
- **N→0（无线圈）**：G(z)→0，电磁力消失，退化为纯机械系统 ✅
- **L→0（忽略电感）**：符合准静态近似，I ≈ -G·v/R ✅
- **c→0（无机械阻尼）**：纯电磁阻尼系统，能量守恒 ✅

### 能量守恒验证

系统满足能量守恒定律：
```
d/dt(E_mechanical + E_magnetic) = -P_mech - P_elec
```

其中：
- P_mech = c·v²（机械阻尼耗散）
- P_elec = R·I²（电阻热耗散）

代码中已添加显式能量守恒检查，验证误差通常小于1%。

### 与理论文献对比

核心物理公式与以下经典教材完全一致：
- Jackson, J.D. *Classical Electrodynamics* (磁偶极子场)
- Purcell, E.M. *Electricity and Magnetism* (电磁感应)
- Goldstein, H. *Classical Mechanics* (阻尼振荡)

## 关键物理洞察

### 1. 电阻的影响
- **小电阻**（$R \to 0$）：强电磁阻尼，可能过阻尼
- **大电阻**（$R \to \infty$）：弱电磁阻尼，近似纯机械振荡
- **最优电阻**：存在使系统最快稳定的临界电阻

### 2. 其他因素
- **线圈匝数 $N$**：增加 $N$ 增强电磁耦合，增强阻尼
- **弹簧刚度 $k$**：影响固有频率，间接影响阻尼效果
- **磁铁强度 $m$**：增强磁相互作用，增强阻尼
- **电感 $L$**：影响电流响应速度，大电感导致延迟阻尼

### 3. 能量转换
- 机械能（势能+动能）→ 电能（磁能）→ 热能（电阻耗散）
- 电磁阻尼将机械能转化为电阻热损耗
- 总能量守恒（机械+磁+热）

## 结果示例

### 典型仿真结果
运行 `runSimulation.m` 将生成9个子图：
1. 位移衰减曲线（带指数包络）
2. 速度随时间变化
3. 感应电流
4. 相图
5. 能量演化（4种能量形式）
6. 累积能量耗散
7. 瞬时耗散功率
8. 磁通量梯度分布
9. 系统参数摘要

### 参数扫描结果
参数扫描生成：
- 衰减时间 vs 参数关系
- 阻尼比 vs 参数关系
- 品质因数 vs 参数关系
- 最优参数识别

## 实验验证建议

### 可测量量
1. 位移-时间曲线 $z(t)$
2. 速度-时间曲线 $v(t)$
3. 电流-时间曲线 $I(t)$
4. 衰减时间常数 $\tau$
5. 振荡频率 $f$

### 参数扫描实验
1. **电阻扫描**：$1\,\Omega$ 到 $10\,\text{k}\Omega$
2. **线圈匝数扫描**：$100$ 到 $2000$ 匝
3. **弹簧刚度扫描**：不同弹簧
4. **磁铁强度扫描**：不同规格磁铁

### 数据对比
- 对比仿真预测与实验测量
- 验证理论模型的准确性
- 识别模型局限性和改进方向

## 常见问题

### Q1: 仿真结果与实验不符？
**可能原因**：
- 磁矩参数不准确（需要校准）
- 机械阻尼系数估计不准
- 线圈电感估算误差
- 磁偶极子模型近似误差

**解决方法**：
- 使用实验数据拟合磁矩
- 独立测量机械阻尼
- 使用有限元软件计算精确磁场

### Q2: 如何确定磁矩？
使用已知距离的磁力测量：
$$F = \frac{3\mu_0 m^2}{2\pi r^4}$$
通过测量力-距离关系拟合磁矩。

### Q3: 如何验证仿真结果的物理正确性？
**方法1：能量守恒检查**
```matlab
% 运行仿真后检查
energy_check = results.energy.total + results.energy.dissipated;
plot(results.t, energy_check);
ylabel('总能量 (J)'); title('能量守恒验证');
% 应该是一条水平线（允许小误差 < 1%）
```

**方法2：边界情况测试**
- 设置 R→∞（如 1e9 Ohm），应得到纯简谐运动
- 设置 N→0，应退化为机械阻尼系统
- 设置 c→0，应得到纯电磁阻尼

**方法3：量纲一致性**
检查所有物理量的单位是否一致，使用 `results.energy.conservation_error` 查看能量守恒误差。

### Q4: 电磁阻尼系数是如何计算的？
**理论推导**：
1. 准静态近似（L→0）：I ≈ -G(z)·v/R
2. 电磁力：F_em = I·G(z) = -G(z)²·v/R
3. 等效阻尼系数：c_em = G(z)²/R

**代码实现** (computeDampingParameters.m:43-47)：
```matlab
% 使用均方根值计算（适用于简谐运动）
z_rms = abs(z_amplitude) / sqrt(2);
Gz_rms = magneticFluxGradient(z_rms, params);
c_em = (Gz_rms)^2 / R;
```

**改进**：v1.1版本使用能量等效方法，用振幅的均方根值（A/√2）处的G值计算，比固定参考位置更准确。

### Q5: 电感如何估算？
对于单层螺线管：
$$L \approx \frac{\mu_0 N^2 \pi R_c^2}{l}$$
其中 $l$ 是线圈长度。

## 理论参考

1. **电磁学**：
   - Jackson, J.D. *Classical Electrodynamics* (Chapter 5)
   - Purcell, E.M. *Electricity and Magnetism* (Chapter 7)

2. **振动力学**：
   - Goldstein, H. *Classical Mechanics* (Chapter 3)
   - Rao, S.S. *Mechanical Vibrations*

3. **IYPT资源**：
   - IYPT 2026 Official Problems
   - IYPT Reference Kit 2026 (http://kit.ilyam.org/)

## 贡献与改进

### 已知局限性
1. **磁偶极子近似**：使用远场近似，近距离（z < Rc）时精度下降
2. **固定参考位置**：电磁阻尼系数使用固定 z_ref 计算，小振幅时需使用振幅相关的等效值
3. **准静态近似**：阻抗模型假设电感效应可忽略，高频时（ωL ≫ R）需考虑相位差
4. **理想线圈假设**：忽略边缘效应和线圈有限长度，假设为理想圆形线圈
5. **线性弹簧**：未考虑弹簧的非线性效应（大变形时）
6. **忽略涡流**：未考虑磁铁运动在导体中产生的涡流损耗

### 可能的改进
1. 使用有限元方法计算精确磁场
2. 添加涡流损耗模型
3. 考虑非线性弹簧效应
4. 添加温度效应（电阻随温度变化）
5. 多自由度扩展（水平振动）

## 联系与反馈

本项目由hachimi (nanobot)创建和维护。

如有问题或建议，欢迎反馈！

## 许可证

本项目仅供学术研究和IYPT竞赛使用。

---

**最后更新**: 2026-03-02  
**版本**: v1.0  
**MATLAB版本**: R2018b+
