clc;
clear;
close all;

%% =========================
% PMSM 制动对比仿真（修正版）
% 1) 普通反向iq制动
% 2) 无泵升弱磁泄放（简化版）
%
% 说明：
% 这是一版“控制策略验证级”仿真，不是完整高保真论文复现。
% 主要用于观察：
%   1. 转速下降
%   2. 母线电压变化
%   3. dq电流轨迹
%% =========================

%% 参数
Rs    = 0.35;         % ohm
Ld    = 0.8e-3;       % H
Lq    = 0.8e-3;       % H
psi_f = 0.035;        % Wb
p     = 4;            % 极对数
J     = 2e-4;         % kg*m^2
B     = 2e-5;         % 粘性阻尼
TL    = 0;            % 负载转矩

Cdc   = 470e-6;       % F
Vdc0  = 48;           % 初始母线电压
Vdc_min = 12;         % 母线最小保护电压

imax   = 12;          % 最大相电流幅值
id_min = -10;         % 退磁保护限制

Ts   = 2e-5;          % 仿真步长
Tend = 0.25;
N    = round(Tend/Ts);
t    = (0:N-1)*Ts;

rpm0 = 6000;
wm0  = rpm0 * 2*pi / 60;

% PI 参数（调稳一点）
Kpd = 1.5;
Kid = 120;
Kpq = 1.5;
Kiq = 120;

% 积分限幅
int_lim = 5;

% 实际电流保护倍率（调试用）
I_clamp_ratio = 1.05;

%% 结果缓存
% 状态: [id iq wm theta Vdc]
x1 = zeros(5, N);    % 普通反向iq制动
x2 = zeros(5, N);    % 无泵升弱磁泄放

% 参考电流缓存
id_ref_1 = zeros(1, N);
iq_ref_1 = zeros(1, N);
id_ref_2 = zeros(1, N);
iq_ref_2 = zeros(1, N);

% 控制输出缓存
ud_1 = zeros(1, N);
uq_1 = zeros(1, N);
ud_2 = zeros(1, N);
uq_2 = zeros(1, N);

% 初值
x1(:,1) = [0; 0; wm0; 0; Vdc0];
x2(:,1) = [0; 0; wm0; 0; Vdc0];

% 积分器
int_d1 = 0; int_q1 = 0;
int_d2 = 0; int_q2 = 0;

%% 主循环
for k = 1:N-1

    %% ============================================================
    % 方案1：普通反向 iq 制动
    %% ============================================================
    id  = x1(1,k);
    iq  = x1(2,k);
    wm  = x1(3,k);
    th  = x1(4,k); %#ok<NASGU>
    Vdc = x1(5,k);

    we = p * wm;

    % 给定
    id_ref = 0;
    iq_ref = -0.8 * imax;

    % 参考限流
    Iref = hypot(id_ref, iq_ref);
    if Iref > imax
        scale = imax / Iref;
        id_ref = id_ref * scale;
        iq_ref = iq_ref * scale;
    end

    id_ref_1(k) = id_ref;
    iq_ref_1(k) = iq_ref;

    % 电流环误差
    ed = id_ref - id;
    eq = iq_ref - iq;

    % 先计算未饱和控制量（用于 anti-windup）
    ud_unsat = Kpd * ed + Kid * int_d1 - we * Lq * iq;
    uq_unsat = Kpq * eq + Kiq * int_q1 + we * (Ld * id + psi_f);

    % 电压限幅
    Umax = Vdc / sqrt(3);
    Umag = hypot(ud_unsat, uq_unsat);

    if Umag > Umax
        scale = Umax / Umag;
        ud = ud_unsat * scale;
        uq = uq_unsat * scale;
        sat_flag = true;
    else
        ud = ud_unsat;
        uq = uq_unsat;
        sat_flag = false;
    end

    % anti-windup: 饱和时减弱积分
    if ~sat_flag
        int_d1 = int_d1 + ed * Ts;
        int_q1 = int_q1 + eq * Ts;
    else
        int_d1 = int_d1 + 0.1 * ed * Ts;
        int_q1 = int_q1 + 0.1 * eq * Ts;
    end

    % 积分限幅
    int_d1 = max(min(int_d1, int_lim), -int_lim);
    int_q1 = max(min(int_q1, int_lim), -int_lim);

    ud_1(k) = ud;
    uq_1(k) = uq;

    % 电机状态方程
    did = (ud - Rs * id + we * Lq * iq) / Ld;
    diq = (uq - Rs * iq - we * (Ld * id + psi_f)) / Lq;

    % 电磁转矩（表贴式简化）
    Te  = 1.5 * p * psi_f * iq;
    dwm = (Te - TL - B * wm) / J;
    dth = we;

    % 逆变器交流侧功率
    Pinv = 1.5 * (ud * id + uq * iq);

    % 外部电源断开，仅母线电容
    dVdc = -Pinv / max(Cdc * Vdc, 1e-6);

    % 状态更新
    x1(:,k+1) = x1(:,k) + Ts * [did; diq; dwm; dth; dVdc];

    % 机械速度限制
    if x1(3,k+1) < 0
        x1(3,k+1) = 0;
    end

    % 实际电流调试保护
    Iamp_next = hypot(x1(1,k+1), x1(2,k+1));
    if Iamp_next > I_clamp_ratio * imax
        scale = (I_clamp_ratio * imax) / Iamp_next;
        x1(1,k+1) = x1(1,k+1) * scale;
        x1(2,k+1) = x1(2,k+1) * scale;
    end

    % 母线下限保护
    x1(5,k+1) = max(Vdc_min, x1(5,k+1));

    %% ============================================================
    % 方案2：无泵升弱磁泄放（简化版）
    %% ============================================================
    id  = x2(1,k);
    iq  = x2(2,k);
    wm  = x2(3,k);
    th  = x2(4,k); %#ok<NASGU>
    Vdc = x2(5,k);

    we = p * wm;

    % 转折速度
    we_th = Rs * imax / max(psi_f, 1e-6);

    % 分段给定（简化）
    if we > we_th
        temp = imax^2 - (psi_f * we / Rs)^2;
        temp = max(temp, 0);
        iq_ref = -sqrt(temp);
        id_ref = -sqrt(max(imax^2 - iq_ref^2, 0));
    else
        iq_ref = -(we * psi_f / Rs);
        iq_ref = max(iq_ref, -imax);
        id_ref = -sqrt(max(imax^2 - iq_ref^2, 0));
    end

    % 退磁保护
    if id_ref < id_min
        id_ref = id_min;
        iq_lim = sqrt(max(imax^2 - id_ref^2, 0));
        iq_ref = -min(abs(iq_ref), iq_lim);
    end

    % 再做一次参考限流
    Iref = hypot(id_ref, iq_ref);
    if Iref > imax
        scale = imax / Iref;
        id_ref = id_ref * scale;
        iq_ref = iq_ref * scale;
    end

    id_ref_2(k) = id_ref;
    iq_ref_2(k) = iq_ref;

    % 电流环误差
    ed = id_ref - id;
    eq = iq_ref - iq;

    % 未饱和控制量
    ud_unsat = Kpd * ed + Kid * int_d2 - we * Lq * iq;
    uq_unsat = Kpq * eq + Kiq * int_q2 + we * (Ld * id + psi_f);

    % 电压限幅
    Umax = Vdc / sqrt(3);
    Umag = hypot(ud_unsat, uq_unsat);

    if Umag > Umax
        scale = Umax / Umag;
        ud = ud_unsat * scale;
        uq = uq_unsat * scale;
        sat_flag = true;
    else
        ud = ud_unsat;
        uq = uq_unsat;
        sat_flag = false;
    end

    % anti-windup
    if ~sat_flag
        int_d2 = int_d2 + ed * Ts;
        int_q2 = int_q2 + eq * Ts;
    else
        int_d2 = int_d2 + 0.1 * ed * Ts;
        int_q2 = int_q2 + 0.1 * eq * Ts;
    end

    % 积分限幅
    int_d2 = max(min(int_d2, int_lim), -int_lim);
    int_q2 = max(min(int_q2, int_lim), -int_lim);

    ud_2(k) = ud;
    uq_2(k) = uq;

    % 电机状态方程
    did = (ud - Rs * id + we * Lq * iq) / Ld;
    diq = (uq - Rs * iq - we * (Ld * id + psi_f)) / Lq;

    % 电磁转矩
    Te  = 1.5 * p * psi_f * iq;
    dwm = (Te - TL - B * wm) / J;
    dth = we;

    % 母线功率
    Pinv = 1.5 * (ud * id + uq * iq);
    dVdc = -Pinv / max(Cdc * Vdc, 1e-6);

    % 状态更新
    x2(:,k+1) = x2(:,k) + Ts * [did; diq; dwm; dth; dVdc];

    % 机械速度限制
    if x2(3,k+1) < 0
        x2(3,k+1) = 0;
    end

    % 实际电流调试保护
    Iamp_next = hypot(x2(1,k+1), x2(2,k+1));
    if Iamp_next > I_clamp_ratio * imax
        scale = (I_clamp_ratio * imax) / Iamp_next;
        x2(1,k+1) = x2(1,k+1) * scale;
        x2(2,k+1) = x2(2,k+1) * scale;
    end

    % 母线下限保护
    x2(5,k+1) = max(Vdc_min, x2(5,k+1));
end

% 补最后一个参考值
id_ref_1(end) = id_ref_1(end-1);
iq_ref_1(end) = iq_ref_1(end-1);
id_ref_2(end) = id_ref_2(end-1);
iq_ref_2(end) = iq_ref_2(end-1);

ud_1(end) = ud_1(end-1);
uq_1(end) = uq_1(end-1);
ud_2(end) = ud_2(end-1);
uq_2(end) = uq_2(end-1);

%% 数据处理
rpm1 = x1(3,:) * 60 / (2*pi);
rpm2 = x2(3,:) * 60 / (2*pi);

%% =========================
% 画图
%% =========================

% 1. 转速对比
figure;
plot(t, rpm1, 'LineWidth', 1.5); hold on;
plot(t, rpm2, 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Speed (rpm)');
legend('普通反向iq制动', '无泵升弱磁泄放');
title('转速对比');

% 2. 母线电压对比
figure;
plot(t, x1(5,:), 'LineWidth', 1.5); hold on;
plot(t, x2(5,:), 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Vdc (V)');
legend('普通反向iq制动', '无泵升弱磁泄放');
title('母线电压对比');

% 3. 无泵升策略：实际电流
figure;
subplot(2,1,1);
plot(t, x2(1,:), 'LineWidth', 1.5);
grid on;
ylabel('id (A)');
title('无泵升策略实际电流');

subplot(2,1,2);
plot(t, x2(2,:), 'LineWidth', 1.5);
grid on;
ylabel('iq (A)');
xlabel('Time (s)');

% 4. 无泵升策略：参考电流 vs 实际电流
figure;
subplot(2,1,1);
plot(t, x2(1,:), 'LineWidth', 1.5); hold on;
plot(t, id_ref_2, '--', 'LineWidth', 1.2);
grid on;
ylabel('id (A)');
legend('id实际', 'id参考');
title('无泵升策略 id 对比');

subplot(2,1,2);
plot(t, x2(2,:), 'LineWidth', 1.5); hold on;
plot(t, iq_ref_2, '--', 'LineWidth', 1.2);
grid on;
ylabel('iq (A)');
xlabel('Time (s)');
legend('iq实际', 'iq参考');
title('无泵升策略 iq 对比');

% 5. dq 轨迹
figure;
plot(x2(1,:), x2(2,:), 'LineWidth', 1.5); hold on;
ang = linspace(0, 2*pi, 400);
plot(imax*cos(ang), imax*sin(ang), '--k', 'LineWidth', 1.2);
grid on;
axis equal;
xlabel('id (A)');
ylabel('iq (A)');
legend('dq实际轨迹', '电流极限圆');
title('无泵升弱磁泄放 dq轨迹');

% 6. 参考 dq 轨迹
figure;
plot(id_ref_2, iq_ref_2, 'LineWidth', 1.5); hold on;
plot(imax*cos(ang), imax*sin(ang), '--k', 'LineWidth', 1.2);
grid on;
axis equal;
xlabel('id_{ref} (A)');
ylabel('iq_{ref} (A)');
legend('dq参考轨迹', '电流极限圆');
title('无泵升弱磁泄放 dq参考轨迹');

% 7. 控制输出电压
figure;
subplot(2,1,1);
plot(t, ud_2, 'LineWidth', 1.2); hold on;
plot(t, uq_2, 'LineWidth', 1.2);
grid on;
ylabel('Voltage (V)');
legend('ud', 'uq');
title('无泵升策略控制输出电压');

subplot(2,1,2);
plot(t, x2(5,:)/sqrt(3), '--k', 'LineWidth', 1.2);
grid on;
ylabel('Umax (V)');
xlabel('Time (s)');
title('电压限幅上限');

%% 打印结果
fprintf('==============================\n');
fprintf('普通反向iq制动: Vdc_max = %.2f V\n', max(x1(5,:)));
fprintf('无泵升弱磁泄放: Vdc_max = %.2f V\n', max(x2(5,:)));
fprintf('普通反向iq制动: 最终转速 = %.2f rpm\n', rpm1(end));
fprintf('无泵升弱磁泄放: 最终转速 = %.2f rpm\n', rpm2(end));
fprintf('==============================\n');