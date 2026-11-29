package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import com.appdev.app.data.repository.AuthRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject

@HiltViewModel
class RootViewModel @Inject constructor(
    authRepository: AuthRepository
) : ViewModel() {
    val session = authRepository.session
}
