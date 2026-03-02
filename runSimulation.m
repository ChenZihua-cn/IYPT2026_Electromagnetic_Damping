%% IYPT 2026 Problem 2: Electrical Damping
% 磁弹簧阻尼系统仿真 - 主运行脚本
% 创建日期: 2026-03-02
% 作者: hachimi (nanobot)

clear; close all; clc;

fprintf('================================================\n');
fprintf('IYPT 2026 Problem 2: Electrical Damping\n');
fprintf('磁弹簧阻尼系统仿真\n');
fprintf('================================================\n\n');

%% 1. 系统参数设置
% 物理常数
params.mu0 = 4*pi*1e-7;        % 真空磁导率 (T·m/A)

% 磁铁参数
params.mass = 0.05;            % 磁铁质量 (kg) - 典型钕铁硼磁铁
params.magnet_moment = 0.05;   % 磁矩 (A·m²) - 需要根据实际情况校准

% 弹簧参数
params.spring_constant = 5;    % 弹簧刚度 (N/m) - 软弹簧
params.damping_coeff = 0.005;  % 机械阻尼系数 (N·s/m) - 小阻尼

% 线圈参数
params.coil_radius = 0.015;    % 线圈半径 (m) - 1.5cm
params.coil_turns = 200;       % 线圈匝数
params.inductance = 0.05;      % 线圈电感 (H) - 估算值

% 电路参数（将用于参数扫描）
params.resistance = 50;        % 总电阻 (Ohm) - 初始值

%% 2. 单次仿真示例
fprintf('>>> 运行单次仿真示例 <<<\n\n');

% 仿真选项
options.tspan = [0, 10];       % 仿真时间范围 (s)
options.y0 = [0.03; 0; 0];     % 初始条件: [位移(m); 速度(m/s); 电流(A)]
options.plotFlag = true;       % 显示图形
options.saveFlag = false;      % 不保存结果

% 运行仿真
results = simulateDamping(params, options);

%% 3. 电阻参数扫描
fprintf('\n>>> 运行电阻参数扫描 <<<\n');
fprintf('研究不同电阻对电磁阻尼的影响\n\n');

% 电阻扫描范围 (从很小到很大)
R_values = logspace(0, 4, 20);  % 1 Ohm 到 10 kOhm，对数间隔

% 运行扫描
sweepOptions.tspan = [0, 8];
sweepOptions.y0 = [0.03; 0; 0];
sweepOptions.plotFlag = true;

sweepResults = parameterSweep(params, 'resistance', R_values, sweepOptions);

%% 4. 其他参数扫描示例（可选）
% 取消注释以运行其他参数扫描

% % 4.1 线圈匝数扫描
% fprintf('\n>>> 运行线圈匝数扫描 <<<\n');
% N_values = [50, 100, 200, 500, 1000, 2000];
% sweepResults_N = parameterSweep(params, 'coil_turns', N_values, sweepOptions);

% % 4.2 弹簧刚度扫描
% fprintf('\n>>> 运行弹簧刚度扫描 <<<\n');
% k_values = [1, 2, 5, 10, 20, 50];
% sweepResults_k = parameterSweep(params, 'spring_constant', k_values, sweepOptions);

% % 4.3 磁铁质量扫描
% fprintf('\n>>> 运行磁铁质量扫描 <<<\n');
% m_values = [0.01, 0.02, 0.05, 0.1, 0.2];
% sweepResults_m = parameterSweep(params, 'mass', m_values, sweepOptions);

%% 5. 理论与仿真对比
fprintf('\n>>> 运行理论与仿真对比 <<<\n\n');
comparison = compareWithTheory(params, options);

%% 6. 结果分析与讨论
fprintf('\n================================================\n');
fprintf('仿真完成！\n');
fprintf('================================================\n\n');

fprintf('关键发现:\n');
fprintf('1. 电磁阻尼与电阻成反比（小电阻 → 强阻尼）\n');
fprintf('2. 存在最优电阻使系统最快稳定（临界阻尼附近）\n');
fprintf('3. 线圈匝数增加会增强电磁耦合，增强阻尼\n');
fprintf('4. 弹簧刚度影响固有频率，间接影响阻尼效果\n\n');

fprintf('建议的实验验证:\n');
fprintf('- 测量不同电阻下的位移衰减曲线\n');
fprintf('- 验证衰减时间与电阻的关系\n');
fprintf('- 确定最优阻尼电阻值\n');
fprintf('- 对比理论与实验结果\n\n');

fprintf('项目文件:\n');
fprintf('- project_documentation.md: 项目文档和理论推导\n');
fprintf('- magneticFluxGradient.m: 磁通量梯度计算\n');
fprintf('- systemEquations.m: 系统微分方程\n');
fprintf('- computeDampingParameters.m: 阻尼参数计算\n');
fprintf('- simulateDamping.m: 主仿真程序\n');
fprintf('- parameterSweep.m: 参数扫描分析\n');
fprintf('- runSimulation.m: 本运行脚本\n');

fprintf('\n祝研究顺利！\n');
