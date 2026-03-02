function results = simulateDamping(params, options)
%SIMULATEDAMPING 磁弹簧阻尼系统的主仿真程序
%   求解耦合微分方程组，分析系统动力学行为
%
%   输入:
%       params  - 系统参数结构体（必需字段见下文）
%       options - 仿真选项（可选）
%           .tspan      - 时间范围 [t0, tf]，默认 [0, 10]
%           .y0         - 初始条件 [z0; v0; I0]，默认 [0.05; 0; 0]
%           .plotFlag   - 是否绘图，默认 true
%           .saveFlag   - 是否保存结果，默认 false
%           .filename   - 保存文件名
%
%   输出:
%       results - 仿真结果结构体
%           .t          - 时间向量
%           .z          - 位移向量
%           .v          - 速度向量
%           .I          - 电流向量
%           .energy     - 能量结构体
%           .dampingParams - 阻尼参数

    %% 参数设置
    
    % 物理常数
    params.mu0 = 4*pi*1e-7;  % 真空磁导率 (T·m/A)
    
    % 默认参数（如果这些字段未提供）
    if ~isfield(params, 'mass'), params.mass = 0.1; end           % kg
    if ~isfield(params, 'damping_coeff'), params.damping_coeff = 0.01; end  % N·s/m
    if ~isfield(params, 'spring_constant'), params.spring_constant = 10; end  % N/m
    if ~isfield(params, 'resistance'), params.resistance = 100; end  % Ohm
    if ~isfield(params, 'inductance'), params.inductance = 0.1; end  % H
    if ~isfield(params, 'magnet_moment'), params.magnet_moment = 0.1; end  % A·m²
    if ~isfield(params, 'coil_radius'), params.coil_radius = 0.02; end  % m
    if ~isfield(params, 'coil_turns'), params.coil_turns = 100; end  % 匝数
    
    % 默认选项
    if nargin < 2, options = struct(); end
    if ~isfield(options, 'tspan'), options.tspan = [0, 10]; end
    if ~isfield(options, 'y0'), options.y0 = [0.05; 0; 0]; end  % 5cm初始位移
    if ~isfield(options, 'plotFlag'), options.plotFlag = true; end
    if ~isfield(options, 'saveFlag'), options.saveFlag = false; end
    
    %% 计算阻尼参数（理论分析）
    fprintf('=== 开始仿真 ===\n');
    fprintf('参数设置:\n');
    fprintf('  质量 m = %.3f kg\n', params.mass);
    fprintf('  机械阻尼 c = %.4f N·s/m\n', params.damping_coeff);
    fprintf('  弹簧刚度 k = %.2f N/m\n', params.spring_constant);
    fprintf('  电阻 R = %.1f Ohm\n', params.resistance);
    fprintf('  电感 L = %.3f H\n', params.inductance);
    fprintf('  磁矩 m_mag = %.3f A·m²\n', params.magnet_moment);
    fprintf('  线圈半径 Rc = %.3f m\n', params.coil_radius);
    fprintf('  线圈匝数 N = %d\n', params.coil_turns);
    
    [zeta, zeta_mech, zeta_em, omega0, Q, tau] = computeDampingParameters(params, options.y0(1));
    
    %% 数值求解
    fprintf('\n正在求解微分方程...\n');
    
    % ODE求解器选项
    odeOptions = odeset('RelTol', 1e-8, 'AbsTol', 1e-10, ...
                        'MaxStep', 0.01, ...
                        'OutputFcn', @(t,y,flag) odeProgress(t,y,flag));
    
    % 求解
    [t, Y] = ode45(@(t,Y) systemEquations(t, Y, params), ...
                   options.tspan, options.y0, odeOptions);
    
    %% 提取结果
    results.t = t;
    results.z = Y(:,1);  % 位移 (m)
    results.v = Y(:,2);  % 速度 (m/s)
    results.I = Y(:,3);  % 电流 (A)
    
    %% 能量分析
    results.energy = computeEnergy(results, params);
    
    %% 阻尼参数
    results.dampingParams.zeta = zeta;
    results.dampingParams.zeta_mech = zeta_mech;
    results.dampingParams.zeta_em = zeta_em;
    results.dampingParams.omega0 = omega0;
    results.dampingParams.Q = Q;
    results.dampingParams.tau = tau;
    
    %% 特征量提取
    % 从仿真结果计算实际衰减时间
    [results.actualTau, results.oscillationFreq] = extractDampingCharacteristics(results);
    
    fprintf('\n仿真结果:\n');
    fprintf('  实际衰减时间常数: %.4f s\n', results.actualTau);
    fprintf('  实际振荡频率: %.4f Hz\n', results.oscillationFreq);
    fprintf('  最终位移: %.6f m\n', results.z(end));
    fprintf('  最大电流: %.6f A\n', max(abs(results.I)));
    
    %% 可视化
    if options.plotFlag
        plotResults(results, params);
    end
    
    %% 保存结果
    if options.saveFlag
        if ~isfield(options, 'filename')
            options.filename = sprintf('simulation_R%d.mat', round(params.resistance));
        end
        save(options.filename, 'results', 'params', 'options');
        fprintf('\n结果已保存至: %s\n', options.filename);
    end
    
    fprintf('=== 仿真完成 ===\n');
end

%% 辅助函数

function stop = odeProgress(t, y, flag)
%ODEPROGRESS 显示ODE求解进度
    stop = false;
    if isempty(flag)
        % 每100步显示一次
        persistent stepCount
        if isempty(stepCount), stepCount = 0; end
        stepCount = stepCount + 1;
        if mod(stepCount, 100) == 0
            fprintf('  时间: %.3f s\r', t(end));
        end
    end
end

function energy = computeEnergy(results, params)
%COMPUTEENERGY 计算各种能量形式并验证能量守恒
    m = params.mass;
    k = params.spring_constant;
    L = params.inductance;
    c = params.damping_coeff;
    R = params.resistance;

    % 弹性势能: E_p = 0.5 * k * z^2
    energy.potential = 0.5 * k * results.z.^2;

    % 动能: E_k = 0.5 * m * v^2
    energy.kinetic = 0.5 * m * results.v.^2;

    % 磁能: E_m = 0.5 * L * I^2
    energy.magnetic = 0.5 * L * results.I.^2;

    % 总机械能
    energy.mechanical = energy.potential + energy.kinetic;

    % 总能量（机械能 + 磁能）
    energy.total = energy.mechanical + energy.magnetic;

    % 初始能量
    energy.E0 = energy.total(1);

    % 计算瞬时功率耗散（显式计算）
    % 机械阻尼功率: P_mech = c * v^2
    P_mech = c * results.v.^2;

    % 电阻热功率: P_elec = R * I^2
    P_elec = R * results.I.^2;

    % 总耗散功率
    P_total = P_mech + P_elec;

    % 计算累积能量耗散（对功率积分）
    energy.dissipated_mech = cumtrapz(results.t, P_mech);
    energy.dissipated_elec = cumtrapz(results.t, P_elec);
    energy.dissipated = energy.dissipated_mech + energy.dissipated_elec;

    % 验证能量守恒
    % E_total(t) + E_dissipated(t) 应该等于 E0
    energy.check = energy.total + energy.dissipated;

    % 计算能量守恒误差（相对误差）
    energy.conservation_error = abs(energy.check - energy.E0) / energy.E0;
    energy.max_conservation_error = max(energy.conservation_error);

    % 显示能量守恒验证结果
    if energy.max_conservation_error < 0.01
        fprintf('  能量守恒验证: 通过 (误差 < 1%%)\n');
    elseif energy.max_conservation_error < 0.05
        fprintf('  能量守恒验证: 良好 (误差 < 5%%)\n');
    else
        fprintf('  能量守恒验证: 需注意 (误差 = %.2f%%)\n', energy.max_conservation_error * 100);
    end
end

function [tau_actual, f_osc] = extractDampingCharacteristics(results)
%EXTRACTDAMPINGCHARACTERISTICS 从仿真结果提取阻尼特征
    
    z = results.z;
    t = results.t;
    
    % 找到所有波峰
    [peaks, peakIdx] = findpeaks(z, 'MinPeakHeight', 0.001, 'MinPeakDistance', 10);
    
    if length(peaks) >= 2
        % 使用对数衰减法计算阻尼比
        % delta = (1/n) * ln(A_i / A_{i+n})
        % zeta = delta / sqrt(4*pi^2 + delta^2)
        
        n = length(peaks) - 1;
        delta = log(peaks(1) / peaks(end)) / n;
        zeta_estimated = delta / sqrt(4*pi^2 + delta^2);
        
        % 衰减时间常数
        tau_actual = 1 / (zeta_estimated * results.dampingParams.omega0);
        
        % 振荡频率
        if length(peakIdx) >= 2
            periods = diff(t(peakIdx));
            T_avg = mean(periods);
            f_osc = 1 / T_avg;
        else
            f_osc = 0;
        end
    else
        % 如果找不到足够的波峰，可能是过阻尼
        % 使用1/e衰减时间
        initial_amp = abs(z(1));
        target_amp = initial_amp / exp(1);
        idx = find(abs(z) < target_amp, 1);
        if isempty(idx)
            tau_actual = t(end);
        else
            tau_actual = t(idx);
        end
        f_osc = 0;
    end
end

function plotResults(results, params)
%PLOTRESULTS 绘制仿真结果
    
    figure('Name', '磁弹簧阻尼系统仿真结果', 'Position', [100 100 1200 800]);
    
    % 1. 位移-时间曲线
    subplot(3, 3, 1);
    plot(results.t, results.z * 1000, 'b-', 'LineWidth', 1.5);  % 转换为mm
    hold on;
    % 绘制指数包络
    if results.dampingParams.zeta < 1
        envelope = results.z(1) * exp(-results.t / results.dampingParams.tau);
        plot(results.t, envelope * 1000, 'r--', 'LineWidth', 1);
        plot(results.t, -envelope * 1000, 'r--', 'LineWidth', 1);
    end
    xlabel('时间 (s)');
    ylabel('位移 (mm)');
    title('位移衰减曲线');
    grid on;
    legend('位移', '指数包络', 'Location', 'best');
    
    % 2. 速度-时间曲线
    subplot(3, 3, 2);
    plot(results.t, results.v * 1000, 'g-', 'LineWidth', 1.5);  % 转换为mm/s
    xlabel('时间 (s)');
    ylabel('速度 (mm/s)');
    title('速度随时间变化');
    grid on;
    
    % 3. 电流-时间曲线
    subplot(3, 3, 3);
    plot(results.t, results.I * 1000, 'r-', 'LineWidth', 1.5);  % 转换为mA
    xlabel('时间 (s)');
    ylabel('电流 (mA)');
    title('感应电流');
    grid on;
    
    % 4. 相图（速度 vs 位移）
    subplot(3, 3, 4);
    plot(results.z * 1000, results.v * 1000, 'b-', 'LineWidth', 1);
    xlabel('位移 (mm)');
    ylabel('速度 (mm/s)');
    title('相图');
    grid on;
    axis equal;
    
    % 5. 能量演化
    subplot(3, 3, 5);
    plot(results.t, results.energy.potential * 1000, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(results.t, results.energy.kinetic * 1000, 'g-', 'LineWidth', 1.5);
    plot(results.t, results.energy.magnetic * 1000, 'r-', 'LineWidth', 1.5);
    plot(results.t, results.energy.total * 1000, 'k--', 'LineWidth', 2);
    xlabel('时间 (s)');
    ylabel('能量 (mJ)');
    title('能量演化');
    legend('势能', '动能', '磁能', '总能量', 'Location', 'best');
    grid on;
    
    % 6. 能量耗散
    subplot(3, 3, 6);
    plot(results.t, results.energy.dissipated * 1000, 'm-', 'LineWidth', 1.5);
    xlabel('时间 (s)');
    ylabel('耗散能量 (mJ)');
    title('累积能量耗散');
    grid on;
    
    % 7. 功率耗散
    subplot(3, 3, 7);
    P_mech = params.damping_coeff * results.v.^2;  % 机械耗散功率
    P_elec = params.resistance * results.I.^2;     % 电阻热功率
    plot(results.t, P_mech * 1000, 'b-', 'LineWidth', 1.5);
    hold on;
    plot(results.t, P_elec * 1000, 'r-', 'LineWidth', 1.5);
    plot(results.t, (P_mech + P_elec) * 1000, 'k--', 'LineWidth', 1.5);
    xlabel('时间 (s)');
    ylabel('功率 (mW)');
    title('瞬时耗散功率');
    legend('机械阻尼', '电阻热损耗', '总耗散', 'Location', 'best');
    grid on;
    
    % 8. 磁通量梯度分布
    subplot(3, 3, 8);
    z_range = linspace(-0.1, 0.1, 100);  % ±10cm
    Gz_range = arrayfun(@(z) magneticFluxGradient(z, params), z_range);
    plot(z_range * 1000, Gz_range, 'b-', 'LineWidth', 1.5);
    xlabel('位置 (mm)');
    ylabel('G(z) (V·s/m)');
    title('磁通量梯度分布');
    grid on;
    
    % 9. 参数显示
    subplot(3, 3, 9);
    axis off;
    text(0.1, 0.9, '系统参数', 'FontSize', 14, 'FontWeight', 'bold');
    text(0.1, 0.8, sprintf('阻尼比 ζ = %.3f', results.dampingParams.zeta), 'FontSize', 11);
    text(0.1, 0.7, sprintf('机械阻尼比 ζ_{mech} = %.3f', results.dampingParams.zeta_mech), 'FontSize', 11);
    text(0.1, 0.6, sprintf('电磁阻尼比 ζ_{em} = %.3f', results.dampingParams.zeta_em), 'FontSize', 11);
    text(0.1, 0.5, sprintf('品质因数 Q = %.2f', results.dampingParams.Q), 'FontSize', 11);
    text(0.1, 0.4, sprintf('理论衰减时间 τ = %.3f s', results.dampingParams.tau), 'FontSize', 11);
    text(0.1, 0.3, sprintf('实际衰减时间 τ_{actual} = %.3f s', results.actualTau), 'FontSize', 11);
    text(0.1, 0.2, sprintf('振荡频率 f = %.3f Hz', results.oscillationFreq), 'FontSize', 11);
    
    sgtitle(sprintf('磁弹簧阻尼系统仿真结果 (R = %.0f Ω)', params.resistance));
end
