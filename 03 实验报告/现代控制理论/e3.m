%% 实验 3：系统能控性与能观性判定
clc; clear; close all;

%% 3.1：判断能控性
disp('题 3.1 结果');
% 1. 定义矩阵 (注意题目中的小数)
A1 = [6.666, -10.6667, -0.3333;
      1,      0,        1;
      0,      1,        2];
B1 = [0; 1; 1];

% 2. 计算能控性矩阵 Qc
Qc1 = ctrb(A1, B1);


% 3. 判断秩
rank_c1 = rank(Qc1);
n1 = length(A1); % 系统阶数

fprintf(['系统阶' ...
    '' ...
    '数 n = %d, 能控矩阵秩 Rank(Qc) = %d\n'], n1, rank_c1);
if rank_c1 == n1
    disp('>> =系统能控 ');
else
    disp('>> 结论：系统是不能控的 ');
end


%%  3.2：判断能观性
disp(' ');
disp('题 3.2 结果');
% 1. 定义矩阵 (A与题3.1相同，C不同)
A2 = A1; 
C2 = [1, 0, 2];

% 2. 计算能观性矩阵 Qo
Qo2 = obsv(A2, C2);
%  Qo2 = [C2; C2*A2; C2*A2^2];

% 3. 判断秩
rank_o2 = rank(Qo2);
n2 = length(A2);

fprintf('系统阶数 n = %d, 能观矩阵秩 Rank(Qo) = %d\n', n2, rank_o2);
if rank_o2 == n2
    disp('>> 系统是能观的 ');
else
    disp('>> 系统是不能观的 ');
end


%% -------- 题 3.3：综合分析与标准形变换 --------
disp(' ');
disp('题 3.3 结果');

% 1. 定义系统
A3 = [0, 2, -1; 
      5, 1,  2; 
     -2, 0,  0];
B3 = [1; 0; -1];
C3 = [1, 1, 0];
D3 = 0;

n3 = length(A3);

% (1) 判断能控性
if rank(ctrb(A3, B3)) == n3
    disp('系统能控');
else
    disp('系统不能控');
end

% (2) 判断能观性
if rank(obsv(A3, C3)) == n3
    disp('(2) 系统能观');
else
    disp('(2) 系统不能观');
end


% 求传递函数，获取特征多项式系数
% 标准形通常由传递函数的分子分母系数直接构造
[num, den] = ss2tf(A3, B3, C3, D3);

% 打印传递函数以便核对
disp('系统传递函数系数：');
disp(['特征方程系数den = ', num2str(den)]);
disp(['分子 num = ', num2str(num)]);


% 提取系数 (a2, a1, a0) 和 (b2, b1, b0)
a = den(2:end); % 去掉最高次项的1


% (3) 构造能控标准形

Ac = [0, 1, 0;
      0, 0, 1;
     -a(3), -a(2), -a(1)]; % 对应 -a0, -a1, -a2

Bc = [0; 0; 1];

Cc = [0, 0, 1]; % 这里的Cc需要通过变换矩阵T计算，或者由分子系数构造

disp('--- (3) 能控标准形矩阵 (Ac, Bc) ---');
disp('Ac = '); disp(Ac);
disp('Bc = '); disp(Bc);

% (4) 构造能观标准形 (Observable Canonical Form)
% 教材常见形式：A最后一列是系数，C最后一列是1
Ao = [0, 0, -a(3);
      1, 0, -a(2);
      0, 1, -a(1)];

Co = [0, 0, 1];

disp('--- (4) 能观标准形矩阵 (Ao, Co) ---');
disp('Ao = '); disp(Ao);
disp('Co = '); disp(Co);