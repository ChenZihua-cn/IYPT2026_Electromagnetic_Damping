function sweepResults = parameterSweep(params, sweepParam, sweepValues, options)
%PARAMETERSWEEP 参数扫描分析
%   系统地改变某个参数，研究其对系统阻尼特性的影响
%
%   输入:
%       params      - 基础系统参数结构体
%       sweepParam  - 要扫描的参数名（字符串），如 'resistance'
%       sweepValues - 参数值的向量
%       options     - 选项（可选）
%           .tspan      - 仿真时间范围，默认 [0, 10]
%           .y0         - 初始条件，默认 [0.05; 0; 0]
%           .plotFlag   - 是否绘图，默认 true
%
%   输出:
%       sweepResults - 扫描结果结构体数组

    fprintf('\n========== 参数扫描 ==========\n');
    fprintf('扫描参数: %s\n', sweepParam);
    fprintf('扫描范围: %s\n', mat2str(sweepValues));
    fprintf('扫描点数: %d\n\n', length(sweepValues));
    
    % 初始化结果存储
    nPoints = length(sweepValues);
    sweepResults = struct();
    sweepResults.paramName = sweepParam;
    sweepResults.paramValues = sweepValues;
    sweepResults.results = cell(nPoints, 1);
    
    % 提取特征量数组
    tau_theory = zeros(nPoints, 1);
    tau_actual = zeros(nPoints, 1);
    zeta_total = zeros(nPoints, 1);
    zeta_em = zeros(nPoints, 1);
    f_osc = zeros(nPoints, 1);
    Q_factor = zeros(nPoints, 1);
    max_current = zeros(nPoints, 1);
    total_energy_dissipated = zeros(nPoints, 1);
    
    % 默认选项
    if nargin < 4, options = struct(); end
    if ~isfield(options, 'tspan'), options.tspan = [0, 10]; end
    if ~isfield(options, 'y0'), options.y0 = [0.05; 0; 0]; end
    if ~isfield(options, 'plotFlag'), options.plotFlag = true; end
    
    % 进行扫描
    for i = 1:nPoints
        fprintf('[%d/%d] %s = %.4f...\n', i, nPoints, sweepParam, sweepValues(i));
        
        % 复制参数并修改扫描参数
        currentParams = params;
        currentParams.(sweepParam) = sweepValues(i);
        
        % 运行仿真
        simOptions = struct();
        simOptions.tspan = options.tspan;
        simOptions.y0 = options.y0;
        simOptions.plotFlag = false;  % 不显示单个仿真图
        simOptions.saveFlag = false;
        
        results = simulateDamping(currentParams, simOptions);
        sweepResults.results{i} = results;
        
        % 提取特征量
        tau_theory(i) = results.dampingParams.tau;
        tau_actual(i) = results.actualTau;
        zeta_total(i) = results.dampingParams.zeta;
        zeta_em(i) = results.dampingParams.zeta_em;
        f_osc(i) = results.oscillationFreq;
        Q_factor(i) = results.dampingParams.Q;
        max_current(i) = max(abs(results.I));
        total_energy_dissipated(i) = results.energy.dissipated(end);
    end
    
    % 存储特征量
    sweepResults.tau_theory = tau_theory;
    sweepResults.tau_actual = tau_actual;
    sweepResults.zeta_total = zeta_total;
    sweepResults.zeta_em = zeta_em;
    sweepResults.f_osc = f_osc;
    sweepResults.Q_factor = Q_factor;
    sweepResults.max_current = max_current;
    sweepResults.total_energy_dissipated = total_energy_dissipated;
    
    fprintf('\n扫描完成！\n');
    
    %% 可视化扫描结果
    if options.plotFlag
        figure('Name', sprintf('%s参数扫描结果', sweepParam), 'Position', [50 50 1400 900]);
        
        % 1. 衰减时间 vs 扫描参数
        subplot(3, 3, 1);
        semilogy(sweepValues, tau_theory, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 6);
        hold on;
        semilogy(sweepValues, tau_actual, 'r-s', 'LineWidth', 1.5, 'MarkerSize', 6);
        xlabel(sweepParam);
        ylabel('衰减时间 τ (s)');
        title('衰减时间随参数变化');
        legend('理论值', '实际值', 'Location', 'best');
        grid on;
        
        % 2. 阻尼比 vs 扫描参数
        subplot(3, 3, 2);
        plot(sweepValues, zeta_total, 'b-o', 'LineWidth', 1.5, 'MarkerSize', 6);
        hold on;
        plot(sweepValues, zeta_em, 'r-s', 'LineWidth', 1.5, 'MarkerSize', 6);
        yline(1, 'k--', '临界阻尼', 'LineWidth', 1.5);
        xlabel(sweepParam);
        ylabel('阻尼比 ζ');
        title('阻尼比随参数变化');
        legend('总阻尼比', '电磁阻尼比', 'Location', 'best');
        grid on;
        
        % 3. 品质因数 vs 扫描参数
        subplot(3, 3, 3);
        semilogy(sweepValues, Q_factor, 'g-o', 'LineWidth', 1.5, 'MarkerSize', 6);
        xlabel(sweepParam);
        ylabel('品质因数 Q');
        title('品质因数随参数变化');
        grid on;
        
        % 4. 振荡频率 vs 扫描参数
        subplot(3, 3, 4);
        plot(sweepValues, f_osc, 'm-o', 'LineWidth', 1.5, 'MarkerSize', 6);
        xlabel(sweepParam);
        ylabel('频率 f (Hz)');
        title('振荡频率随参数变化');
        grid on;
        
        % 5. 最大电流 vs 扫描参数
        subplot(3, 3, 5);
        plot(sweepValues, max_current * 1000, 'c-o', 'LineWidth', 1.5, 'MarkerSize', 6);  % mA
        xlabel(sweepParam);
        ylabel('最大电流 (mA)');
        title('最大感应电流随参数变化');
        grid on;
        
        % 6. 总能量耗散 vs 扫描参数
        subplot(3, 3, 6);
        plot(sweepValues, total_energy_dissipated * 1000, 'k-o', 'LineWidth', 1.5, 'MarkerSize', 6);  % mJ
        xlabel(sweepParam);
        ylabel('能量耗散 (mJ)');
        title('总能量耗散随参数变化');
        grid on;
        
        % 7. 叠加位移曲线
        subplot(3, 3, 7);
        hold on;
        colors = jet(nPoints);
        for i = 1:nPoints
            results = sweepResults.results{i};
            plot(results.t, results.z * 1000, 'Color', colors(i,:), 'LineWidth', 1);
        end
        xlabel('时间 (s)');
        ylabel('位移 (mm)');
        title('不同参数下的位移曲线');
        colormap(jet);
        c = colorbar;
        c.Label.String = sweepParam;
        grid on;
        
        % 8. 阻尼比分解
        subplot(3, 3, 8);
        zeta_mech = zeta_total - zeta_em;  % 机械阻尼比
        area(sweepValues, [zeta_mech, zeta_em]);
        xlabel(sweepParam);
        ylabel('阻尼比 ζ');
        title('阻尼比组成');
        legend('机械阻尼', '电磁阻尼', 'Location', 'best');
        grid on;
        
        % 9. 最优参数分析
        subplot(3, 3, 9);
        % 找到使阻尼最强的参数（最小衰减时间）
        [minTau, minIdx] = min(tau_actual);
        optimalParam = sweepValues(minIdx);
        
        bar([tau_theory(minIdx), tau_actual(minIdx)]);
        set(gca, 'XTickLabel', {'理论', '实际'});
        ylabel('衰减时间 (s)');
        title(sprintf('最优参数: %s = %.2f', sweepParam, optimalParam));
        grid on;
        
        sgtitle(sprintf('%s参数扫描分析', sweepParam));
    end
    
    %% 生成报告
    fprintf('\n========== 扫描结果摘要 ==========\n');
    fprintf('最优阻尼条件:\n');
    [minTau, minIdx] = min(tau_actual);
    fprintf('  %s = %.4f\n', sweepParam, sweepValues(minIdx));
    fprintf('  最小衰减时间: %.4f s\n', minTau);
    fprintf('  对应阻尼比: %.4f\n', zeta_total(minIdx));
    
    fprintf('\n最弱阻尼条件:\n');
    [maxTau, maxIdx] = max(tau_actual);
    fprintf('  %s = %.4f\n', sweepParam, sweepValues(maxIdx));
    fprintf('  最大衰减时间: %.4f s\n', maxTau);
    fprintf('  对应阻尼比: %.4f\n', zeta_total(maxIdx));
    
    fprintf('===================================\n');
end
