//! Kernel sensor implementation removed. OS and GPU driver statistics stay in argus-core.
use argus_core::hardware::{CpuSensors, MemorySensors, SensorState};
use std::time::Duration;
pub const MAX_SENSOR_POLL: Duration = Duration::from_secs(30);
pub(crate) mod guard {
    pub(crate) const FILES: &[&str] = &[];
    pub(crate) fn stopped() {}
}
pub(crate) struct SensorMonitor {
    #[cfg(test)]
    reader: Option<crate::snapshot::Reader<CpuSensors>>,
    #[cfg(test)]
    memory: Option<crate::snapshot::Reader<MemorySensors>>,
}
impl SensorMonitor {
    pub fn spawn() -> Self {
        Self {
            #[cfg(test)]
            reader: None,
            #[cfg(test)]
            memory: None,
        }
    }
    pub fn snapshot(&self) -> CpuSensors {
        #[cfg(test)]
        if let Some(reader) = &self.reader {
            return reader.snapshot().as_deref().cloned().unwrap_or_default();
        }
        CpuSensors::unavailable(SensorState::Unsupported)
    }
    pub fn memory(&self) -> Option<MemorySensors> {
        #[cfg(test)]
        if let Some(reader) = &self.memory {
            return reader.snapshot().as_deref().cloned();
        }
        None
    }
    pub fn shutdown(&self) {
        #[cfg(test)]
        {
            if let Some(reader) = &self.reader {
                reader.stop();
            }
            if let Some(reader) = &self.memory {
                reader.stop();
            }
        }
    }
    #[cfg(test)]
    pub fn disabled() -> Self {
        Self::spawn()
    }
    #[cfg(test)]
    pub fn with_reader(read: impl FnMut() -> CpuSensors + Send + 'static) -> Self {
        Self {
            reader: Some(crate::snapshot::Reader::spawn(
                "test-sensors",
                crate::snapshot::tests::POLICY,
                move || crate::snapshot::tests::Callback(read),
            )),
            memory: None,
        }
    }
    #[cfg(test)]
    pub fn with_memory_reader(read: impl FnMut() -> MemorySensors + Send + 'static) -> Self {
        Self {
            reader: None,
            memory: Some(crate::snapshot::Reader::spawn(
                "test-memory",
                crate::snapshot::tests::POLICY,
                move || crate::snapshot::tests::Callback(read),
            )),
        }
    }
}
pub struct SensorClient;
impl SensorClient {
    pub fn spawn() -> Self {
        Self
    }
    pub fn disable(&mut self) {}
    pub fn enrich(
        &mut self,
        snapshot: &mut argus_core::Snapshot,
        _enabled: bool,
        _cadence: Duration,
        _stale_after: Duration,
    ) {
        snapshot.hardware.cpu_sensors = None;
        snapshot.hardware.memory_sensors = None;
    }
}
