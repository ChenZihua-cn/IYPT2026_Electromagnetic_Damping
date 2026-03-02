function comparison = compareWithTheory(params, options)
%COMPAREWITHTHEORY 与IYPT参考工具包中的理论对比
%   对比仿真结果与理论预测，验证模型的准确性
%
%   输入:
%       params  - 系统参数
%       options - 选项
%   输出:
%       comparison - 对比结果结构体

    fprintf('\n========== 理论与仿真对比分析 ==========\n\n');
    
    %% 1. 理论预测
    fprintf('1. 理论预测（基于线性化分析）\n');
    
    % 提取参数
    m = params.mass;
    c = params.damping_coeff;
    k = params.spring_constant;
    R = params.resistance;
    L = params.inductance;
    mu0 = params.mu0;
    m_mag = params.magnet_moment;
    Rc = params.coil_radius;
    N = params.coil_turns;
    
    % 固有频率
    omega0_theory = sqrt(k / m);
    f0_theory = omega0_theory / (2*pi);
    fprintf('  固有角频率 ω₀ = √(k/m) = %.4f rad/s\n', omega0_theory);
    fprintf('  固有频率 f₀ = %.4f Hz\n', f0_theory);
    
    % 机械阻尼
    zeta_mech_theory = c / (2*sqrt(m*k));
    fprintf('  机械阻尼比 ζ_mech = c/(2√(km)) = %.4f\n', zeta_mech_theory);
    
    % 电磁阻尼（改进的等效电路模型）
    % 在平衡位置附近，感应电动势与速度成正比
    % EMF = -G(z)*v ≈ -G'(0)*z*v ≈ -G_ref*v （对于小振动）

    % 使用参考位置的G值
    z_ref = 0.01;  % 1cm参考振幅
    G_ref = magneticFluxGradient(z_ref, params);

    % 等效电磁阻尼系数（包含电感效应的改进模型）
    % 准静态近似（L→0）：c_em0 = G²/R
    c_em0 = (G_ref)^2 / R;

    % 考虑电感的完整模型（阻抗模型）
    % 总阻抗：Z = √(R² + (ωL)²)
    % 有功功率修正因子：R/Z
    omega0 = omega0_theory;
    Z = sqrt(R^2 + (omega0 * L)^2);

    % 改进的电磁阻尼系数
    c_em_theory = c_em0 * (R / Z)^2;  % 包含电感修正
    zeta_em_theory = c_em_theory / (2*sqrt(m*k));

    fprintf('  电磁阻尼系数（准静态） c_em0 = G²/R = %.6f N·s/m\n', c_em0);
    fprintf('  电磁阻尼系数（含电感） c_em = %.6f N·s/m\n', c_em_theory);
    fprintf('  阻抗修正因子 α = (R/Z)² = %.4f\n', (R/Z)^2);
    fprintf('  电磁阻尼比 ζ_em = %.4f\n', zeta_em_theory);
    
    % 总阻尼
    zeta_total_theory = zeta_mech_theory + zeta_em_theory;
    fprintf('  总阻尼比 ζ = ζ_mech + ζ_em = %.4f\n', zeta_total_theory);
    
    % 阻尼振荡频率（欠阻尼情况）
    if zeta_total_theory < 1
        omega_d_theory = omega0_theory * sqrt(1 - zeta_total_theory^2);
        f_d_theory = omega_d_theory / (2*pi);
        fprintf('  阻尼振荡频率 ω_d = %.4f rad/s\n', omega_d_theory);
        fprintf('  阻尼振荡频率 f_d = %.4f Hz\n', f_d_theory);
    else
        fprintf('  系统为过阻尼，无振荡\n');
    end
    
    % 衰减时间常数
    tau_theory = 1 / (zeta_total_theory * omega0_theory);
    fprintf('  衰减时间常数 τ = 1/(ζω₀) = %.4f s\n', tau_theory);
    
    %% 2. 数值仿真
    fprintf('\n2. 数值仿真结果\n');
    
    % 运行仿真
    if nargin < 2
        options = struct();
    end
    if ~isfield(options, 'tspan'), options.tspan = [0, 10]; end
    if ~isfield(options, 'y0'), options.y0 = [0.03; 0; 0]; end
    
    simOptions = options;
    simOptions.plotFlag = false;
    results = simulateDamping(params, simOptions);
    
    % 提取仿真结果
    omega0_sim = results.dampingParams.omega0;
    zeta_total_sim = results.dampingParams.zeta;
    zeta_mech_sim = results.dampingParams.zeta_mech;
    zeta_em_sim = results.dampingParams.zeta_em;
    tau_sim = results.actualTau;
    f_sim = results.oscillationFreq;
    
    fprintf('  仿真固有角频率 ω₀ = %.4f rad/s\n', omega0_sim);
    fprintf('  仿真阻尼比 ζ = %.4f\n', zeta_total_sim);
    fprintf('  仿真机械阻尼比 ζ_mech = %.4f\n', zeta_mech_sim);
    fprintf('  仿真电磁阻尼比 ζ_em = %.4f\n', zeta_em_sim);
    fprintf('  仿真振荡频率 f = %.4f Hz\n', f_sim);
    fprintf('  仿真衰减时间 τ = %.4f s\n', tau_sim);
    
    %% 3. 对比分析
    fprintf('\n3. 对比分析\n');
    
    % 计算相对误差
    error_omega0 = abs(omega0_sim - omega0_theory) / omega0_theory * 100;
    error_zeta = abs(zeta_total_sim - zeta_total_theory) / zeta_total_theory * 100;
    error_tau = abs(tau_sim - tau_theory) / tau_theory * 100;
    
    fprintf('  固有频率相对误差: %.2f%%\n', error_omega0);
    fprintf('  阻尼比相对误差: %.2f%%\n', error_zeta);
    fprintf('  衰减时间相对误差: %.2f%%\n', error_tau);
    
    %% 4. 与IYPT参考理论的对比
    fprintf('\n4. IYPT参考理论对比\n');
    
    % IYPT参考工具包中可能包含的理论模型
    % 这里我们实现一些常见的理论近似
    
    % 4.1 能量法估算
    % 每周期能量损失
    fprintf('  能量法分析:\n');
    
    if f_sim > 0
        T = 1 / f_sim;  % 周期
        
        % 估算平均功率耗散
        P_mech_avg = params.damping_coeff * mean(results.v.^2);
        P_elec_avg = params.resistance * mean(results.I.^2);
        P_total_avg = P_mech_avg + P_elec_avg;
        
        fprintf('    平均机械耗散功率: %.6f W\n', P_mech_avg);
        fprintf('    平均电磁耗散功率: %.6f W\n', P_elec_avg);
        fprintf('    平均总耗散功率: %.6f W\n', P_total_avg);
        
        % 每周期能量损失
        Delta_E = P_total_avg * T;
        E_total = results.energy.E0;
        
        fprintf('    每周期能量损失: %.6f J\n', Delta_E);
        fprintf('    相对能量损失: %.2f%%\n', Delta_E/E_total*100);
        
        % 对数衰减量
        delta = log(E_total / (E_total - Delta_E));
        fprintf('    对数衰减量 δ: %.4f\n', delta);
        
        % 从能量法计算阻尼比
        zeta_from_energy = delta / sqrt(4*pi^2 + delta^2);
        fprintf('    能量法估算阻尼比: %.4f\n', zeta_from_energy);
    end
    
    % 4.2 阻抗模型
    fprintf('  阻抗模型分析:\n');
    
    % 运动感应的等效电阻
    % 对于简谐运动 z = A*cos(ωt)，v = -A*ω*sin(ωt)
    % 感应电动势 EMF = -G*v = G*A*ω*sin(ωt)
    % 等效阻抗 Z = R + iωL
    
    if f_sim > 0
        omega = 2*pi*f_sim;
        Z_mag = sqrt(R^2 + (omega*L)^2);
        phase = atan(omega*L / R);
        
        fprintf('    角频率 ω = %.4f rad/s\n', omega);
        fprintf('    阻抗幅值 |Z| = %.4f Ω\n', Z_mag);
        fprintf('    阻抗相位 φ = %.4f rad (%.2f°)\n', phase, rad2deg(phase));
        
        % 有功功率（热损耗）
        I_rms = rms(results.I);
        P_active = R * I_rms^2;
        fprintf('    电流有效值 I_rms = %.6f A\n', I_rms);
        fprintf('    有功功率 P = %.6f W\n', P_active);
    end
    
    %% 5. 可视化对比
    fprintf('\n5. 生成对比可视化...\n');
    
    figure('Name', '理论与仿真对比', 'Position', [100 100 1400 800]);
    
    % 5.1 位移对比：理论包络 vs 仿真
    subplot(3, 3, 1);
    t = results.t;
    z = results.z;
    
    if zeta_total_theory < 1
        % 理论包络
        A0 = abs(options.y0(1));
        envelope_theory = A0 * exp(-t / tau_theory);
        plot(t, z*1000, 'b-', 'LineWidth', 1.5);
        hold on;
        plot(t, envelope_theory*1000, 'r--', 'LineWidth', 2);
        plot(t, -envelope_theory*1000, 'r--', 'LineWidth', 2);
        xlabel('时间 (s)');
        ylabel('位移 (mm)');
        title('理论包络 vs 仿真');
        legend('仿真', '理论包络', 'Location', 'best');
        grid on;
    end
    
    % 5.2 阻尼比对比
    subplot(3, 3, 2);
    categories = {'机械阻尼', '电磁阻尼', '总阻尼'};
    theory_values = [zeta_mech_theory, zeta_em_theory, zeta_total_theory];
    sim_values = [zeta_mech_sim, zeta_em_sim, zeta_total_sim];
    
    x = 1:3;
    width = 0.35;
    bar(x - width/2, theory_values, width, 'FaceColor', 'b');
    hold on;
    bar(x + width/2, sim_values, width, 'FaceColor', 'r');
    set(gca, 'XTick', x, 'XTickLabel', categories);
    ylabel('阻尼比 ζ');
    title('阻尼比对比');
    legend('理论', '仿真', 'Location', 'best');
    grid on;
    
    % 5.3 频率对比
    subplot(3, 3, 3);
    if zeta_total_theory < 1
        freq_categories = {'固有频率', '阻尼频率'};
        freq_theory = [f0_theory, f_d_theory];
        freq_sim = [omega0_sim/(2*pi), f_sim];
        
        x = 1:2;
        bar(x - width/2, freq_theory, width, 'FaceColor', 'b');
        hold on;
        bar(x + width/2, freq_sim, width, 'FaceColor', 'r');
        set(gca, 'XTick', x, 'XTickLabel', freq_categories);
        ylabel('频率 (Hz)');
        title('频率对比');
        legend('理论', '仿真', 'Location', 'best');
        grid on;
    end
    
    % 5.4 能量对比
    subplot(3, 3, 4);
    E_total_theory = 0.5 * k * options.y0(1)^2;  % 初始弹性势能
    E_total_sim = results.energy.E0;
    
    bar([E_total_theory, E_total_sim] * 1000);
    set(gca, 'XTickLabel', {'理论', '仿真'});
    ylabel('初始能量 (mJ)');
    title('初始能量对比');
    grid on;
    
    % 5.5 功率耗散对比
    subplot(3, 3, 5);
    if f_sim > 0
        P_categories = {'机械耗散', '电磁耗散', '总耗散'};
        P_theory = [c*mean(results.v.^2), 0, 0];  % 理论机械耗散
        P_sim = [P_mech_avg, P_elec_avg, P_total_avg];
        
        x = 1:3;
        bar(x - width/2, P_theory*1000, width, 'FaceColor', 'b');
        hold on;
        bar(x + width/2, P_sim*1000, width, 'FaceColor', 'r');
        set(gca, 'XTick', x, 'XTickLabel', P_categories);
        ylabel('平均功率 (mW)');
        title('功率耗散对比');
        legend('理论', '仿真', 'Location', 'best');
        grid on;
    end
    
    % 5.6 误差分析
    subplot(3, 3, 6);
    error_categories = {'固有频率', '阻尼比', '衰减时间'};
    errors = [error_omega0, error_zeta, error_tau];
    
    bar(errors);
    set(gca, 'XTickLabel', error_categories);
    ylabel('相对误差 (%)');
    title('理论与仿真误差');
    grid on;
    
    % 5.7-5.9 详细数据表
    for i = 7:9
        subplot(3, 3, i);
        axis off;
    end
    
    % 在子图7显示理论值
    subplot(3, 3, 7);
    text(0.1, 0.9, '理论预测', 'FontSize', 12, 'FontWeight', 'bold');
    text(0.1, 0.8, sprintf('ω₀ = %.4f rad/s', omega0_theory), 'FontSize', 10);
    text(0.1, 0.7, sprintf('ζ = %.4f', zeta_total_theory), 'FontSize', 10);
    text(0.1, 0.6, sprintf('τ = %.4f s', tau_theory), 'FontSize', 10);
    if zeta_total_theory < 1
        text(0.1, 0.5, sprintf('f_d = %.4f Hz', f_d_theory), 'FontSize', 10);
    end
    
    % 在子图8显示仿真值
    subplot(3, 3, 8);
    text(0.1, 0.9, '仿真结果', 'FontSize', 12, 'FontWeight', 'bold');
    text(0.1, 0.8, sprintf('ω₀ = %.4f rad/s', omega0_sim), 'FontSize', 10);
    text(0.1, 0.7, sprintf('ζ = %.4f', zeta_total_sim), 'FontSize', 10);
    text(0.1, 0.6, sprintf('τ = %.4f s', tau_sim), 'FontSize', 10);
    text(0.1, 0.5, sprintf('f = %.4f Hz', f_sim), 'FontSize', 10);
    
    % 在子图9显示误差
    subplot(3, 3, 9);
    text(0.1, 0.9, '相对误差', 'FontSize', 12, 'FontWeight', 'bold');
    text(0.1, 0.8, sprintf('频率: %.2f%%', error_omega0), 'FontSize', 10);
    text(0.1, 0.7, sprintf('阻尼比: %.2f%%', error_zeta), 'FontSize', 10);
    text(0.1, 0.6, sprintf('衰减时间: %.2f%%', error_tau), 'FontSize', 10);
    
    sgtitle(sprintf('理论与仿真对比分析 (R = %.0f Ω)', R));
    
    %% 6. 输出对比结果
    comparison.theory.omega0 = omega0_theory;
    comparison.theory.zeta = zeta_total_theory;
    comparison.theory.tau = tau_theory;
    comparison.theory.f = f_d_theory;
    
    comparison.simulation.omega0 = omega0_sim;
    comparison.simulation.zeta = zeta_total_sim;
    comparison.simulation.tau = tau_sim;
    comparison.simulation.f = f_sim;
    
    comparison.error.omega0 = error_omega0;
    comparison.error.zeta = error_zeta;
    comparison.error.tau = error_tau;
    
    comparison.results = results;
    
    fprintf('\n========== 对比分析完成 ==========\n');
    
    % 结论
    fprintf('\n结论:\n');
    if max([error_omega0, error_zeta, error_tau]) < 5
        fprintf('  仿真结果与理论预测吻合良好（误差 < 5%%）\n');
        fprintf('  模型准确性高，可用于进一步分析\n');
    elseif max([error_omega0, error_zeta, error_tau]) < 15
        fprintf('  仿真结果与理论预测基本吻合（误差 < 15%%）\n');
        fprintf('  模型有一定准确性，但可能需要改进\n');
    else
        fprintf('  仿真结果与理论预测存在较大偏差（误差 > 15%%）\n');
        fprintf('  建议检查模型假设和参数设置\n');
    end
end
