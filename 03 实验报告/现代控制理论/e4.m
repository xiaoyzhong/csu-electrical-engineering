clc; clear; close all;

%% 李氏第一法 间接法
% 1. 定义系统矩阵

A = [0  2 -1;
     5  1  2;
    -2  0  0];

B = [1; 
     0; 
    -1];

C = [1  1  0];

D = 0; % 输出方程 y=Cx，没有直接的前馈项 Du，所以 D=0


% z: 零点 (Zeros), p: 极点 (Poles), k: 增益 (Gain)
[z, p, k] = ss2zp(A, B, C, D);

disp('计算得到的极点 p (Poles):');
disp(p);

% 判据：如果所有极点的实部都小于 0，则系统渐近稳定。
%       只要有一个极点的实部大于 0，则系统不稳定。

max_real_part = max(real(p)); % 找到实部最大的极点


if max_real_part > 0
    disp('存在位于右半平面的极点，系统不稳定');
elseif max_real_part == 0
    disp('存在虚轴上的极点，系统临界稳定或不稳定');
else
    disp('所有极点均位于左半平面，系统渐近稳定');
end


%% 李氏第二法 直接法

% (1) 选定正定矩阵 Q (代表能量耗散速率，任意正定即可，通常取 I)
Q = eye(size(A)); 

% (2) 求解李雅普诺夫方程: A'P + PA = -Q
% MATLAB内置 lyap(A,Q) 求解的是 AX + XA' + Q = 0
% 因此需输入 A' 才能对应标准方程 A'P + PA = -Q
P = lyap(A', Q);

% 3. 稳定性判定
disp('--- 计算结果 ---');
disp('解得矩阵 P = ');
disp(P);

% --- 计算各阶顺序主子式 ---

Delta1 = det(P(1,1));

Delta2 = det(P(1:2, 1:2));

Delta3 = det(P);

disp('各阶顺序主子式的值：');
fprintf('Delta1 = %.4f\n', Delta1);
fprintf('Delta2 = %.4f\n', Delta2);
fprintf('Delta3 = %.4f\n', Delta3);

disp('--- 结论 ---');
% 原理：P 正定 <==> Delta1 > 0 且 Delta2 > 0 且 Delta3 > 0
if (Delta1 > 0) && (Delta2 > 0) && (Delta3 > 0)
    disp('所有顺序主子式 > 0 => P 是正定矩阵 系统稳定');
else
    % 只要有一个主子式 <= 0，P 就不是正定矩阵
    disp('存在非正的顺序主子式 => P 非正定  系统不稳定');
end
